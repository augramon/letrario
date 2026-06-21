import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/error_handler.dart';
import '../../domain/models/book.dart';
import '../services/books_service.dart';

/// Camada de aplicação para a busca de livros.
///
/// Converte os volumes brutos em [Book] e qualquer falha em [AppException]
/// (via [ErrorHandler]), de modo que a UI nunca receba erros técnicos.
class BooksRepository {
  BooksRepository(this._service);

  final BooksService _service;

  Future<List<Book>> search(
    String query, {
    CancelToken? cancelToken,
  }) async {
    try {
      // Agrega várias páginas: uma só costuma ser dominada por edições dos
      // títulos mais populares, escondendo outros volumes da mesma obra.
      final volumes = <Map<String, dynamic>>[];
      for (var page = 0; page < ApiConstants.maxSearchPages; page++) {
        final pageItems = await _service.searchVolumes(
          query,
          startIndex: page * ApiConstants.searchPageSize,
          cancelToken: cancelToken,
        );
        volumes.addAll(pageItems);
        // Página incompleta significa que não há mais resultados.
        if (pageItems.length < ApiConstants.searchPageSize) break;
      }

      final books = volumes
          .map(Book.fromVolume)
          // Mantém apenas livros oficialmente publicados (com ISBN registrado),
          // descartando digitalizações e entradas sem procedência.
          .where((book) => book.hasIsbn)
          // Remove resumos, guias de estudo e afins, que poluem a busca.
          .where((book) => !_isStudyAid(book))
          .toList();
      return _dedupeEditions(books);
    } catch (error) {
      throw ErrorHandler.handle(error);
    }
  }

  /// Detecta "livros" que na verdade são resumos, análises ou guias de estudo
  /// de terceiros — costumam ter ISBN próprio e burlam o filtro acima.
  static bool _isStudyAid(Book book) {
    final haystack = '${book.title} ${book.subtitle ?? ''} '
            '${book.publisher ?? ''}'
        .toLowerCase();
    return _studyAidPatterns.any(haystack.contains);
  }

  static const List<String> _studyAidPatterns = [
    'summary of',
    'summary:',
    'resumo de',
    'resumo do livro',
    'study guide',
    'guia de estudo',
    'guia de leitura',
    'analysis of',
    'key takeaways',
    'sparknotes',
    'cliffsnotes',
    'sidekick',
    'conversation starters',
  ];

  /// Colapsa múltiplas edições da mesma obra num único resultado.
  ///
  /// A chave é título + primeiro autor normalizados; entre edições equivalentes,
  /// preserva a mais "completa" (com capa, mais avaliações e descrição).
  static List<Book> _dedupeEditions(List<Book> books) {
    final byWork = <String, Book>{};
    final order = <String>[];
    for (final book in books) {
      final key = _workKey(book);
      final existing = byWork[key];
      if (existing == null) {
        byWork[key] = book;
        order.add(key);
      } else if (_editionScore(book) > _editionScore(existing)) {
        byWork[key] = book;
      }
    }
    return [for (final key in order) byWork[key]!];
  }

  /// Pontua o quão completa é uma edição, para escolher a melhor representante.
  static int _editionScore(Book book) {
    var score = 0;
    if (book.thumbnailUrl != null) score += 8;
    if (book.description != null && book.description!.isNotEmpty) score += 4;
    score += (book.ratingsCount ?? 0).clamp(0, 1000);
    if (book.isbn13 != null) score += 2;
    return score;
  }

  /// Chave de obra: título + primeiro autor, sem acentuação nem pontuação.
  static String _workKey(Book book) {
    final author = book.authors.isNotEmpty ? book.authors.first : '';
    return '${_normalize(book.title)}|${_normalize(author)}';
  }

  static String _normalize(String value) {
    final lowered = value.toLowerCase();
    final buffer = StringBuffer();
    for (final rune in lowered.runes) {
      buffer.write(_diacritics[rune] ?? String.fromCharCode(rune));
    }
    return buffer
        .toString()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .trim();
  }

  /// Mapeia caracteres acentuados comuns em português para o equivalente ASCII.
  static const Map<int, String> _diacritics = {
    0x00e1: 'a', 0x00e0: 'a', 0x00e2: 'a', 0x00e3: 'a', 0x00e4: 'a', // á à â ã ä
    0x00e9: 'e', 0x00e8: 'e', 0x00ea: 'e', 0x00eb: 'e', // é è ê ë
    0x00ed: 'i', 0x00ec: 'i', 0x00ee: 'i', 0x00ef: 'i', // í ì î ï
    0x00f3: 'o', 0x00f2: 'o', 0x00f4: 'o', 0x00f5: 'o', 0x00f6: 'o', // ó ò ô õ ö
    0x00fa: 'u', 0x00f9: 'u', 0x00fb: 'u', 0x00fc: 'u', // ú ù û ü
    0x00e7: 'c', // ç
    0x00f1: 'n', // ñ
  };
}
