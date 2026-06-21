/// Livro retornado pela Google Books API (um "volume").
///
/// Mantém apenas os campos usados pela UI; a conversão a partir do JSON bruto
/// fica centralizada em [Book.fromVolume].
class Book {
  const Book({
    required this.id,
    required this.title,
    this.subtitle,
    this.authors = const [],
    this.description,
    this.thumbnailUrl,
    this.publishedDate,
    this.pageCount,
    this.categories = const [],
    this.averageRating,
    this.ratingsCount,
    this.publisher,
    this.isbn13,
    this.isbn10,
  });

  final String id;
  final String title;
  final String? subtitle;
  final List<String> authors;
  final String? description;
  final String? thumbnailUrl;
  final String? publishedDate;
  final int? pageCount;
  final List<String> categories;
  final double? averageRating;
  final int? ratingsCount;
  final String? publisher;
  final String? isbn13;
  final String? isbn10;

  /// ISBN preferindo o de 13 dígitos.
  String? get isbn => isbn13 ?? isbn10;

  /// Indica um livro oficialmente publicado (possui ISBN registrado).
  bool get hasIsbn => isbn13 != null || isbn10 != null;

  /// Autores formatados, ou rótulo neutro quando ausentes.
  String get authorsLabel =>
      authors.isEmpty ? 'Autor desconhecido' : authors.join(', ');

  /// Ano extraído de [publishedDate] (ex.: "2011-05-09" -> "2011").
  String? get year {
    final raw = publishedDate;
    if (raw == null) return null;
    return RegExp(r'\d{4}').firstMatch(raw)?.group(0);
  }

  factory Book.fromVolume(Map<String, dynamic> json) {
    final info = (json['volumeInfo'] as Map<String, dynamic>?) ?? const {};
    final images = (info['imageLinks'] as Map<String, dynamic>?) ?? const {};
    final rawThumbnail =
        (images['thumbnail'] ?? images['smallThumbnail']) as String?;

    // Identificadores da indústria: ISBN_13 / ISBN_10 marcam livros oficiais.
    String? isbn13;
    String? isbn10;
    for (final raw in (info['industryIdentifiers'] as List?) ?? const []) {
      if (raw is! Map) continue;
      final identifier = raw['identifier'] as String?;
      switch (raw['type']) {
        case 'ISBN_13':
          isbn13 = identifier;
        case 'ISBN_10':
          isbn10 = identifier;
      }
    }

    return Book(
      id: (json['id'] as String?) ?? '',
      title: (info['title'] as String?) ?? 'Sem título',
      subtitle: info['subtitle'] as String?,
      authors:
          (info['authors'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      description: info['description'] as String?,
      thumbnailUrl: _toHttps(rawThumbnail),
      publishedDate: info['publishedDate'] as String?,
      pageCount: (info['pageCount'] as num?)?.toInt(),
      categories:
          (info['categories'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      averageRating: (info['averageRating'] as num?)?.toDouble(),
      ratingsCount: (info['ratingsCount'] as num?)?.toInt(),
      publisher: info['publisher'] as String?,
      isbn13: isbn13,
      isbn10: isbn10,
    );
  }

  /// A Google Books serve capas em `http://`; força `https://` para evitar
  /// bloqueio de conteúdo misto (principalmente na web).
  static String? _toHttps(String? url) {
    if (url == null || url.isEmpty) return null;
    return url.startsWith('http://')
        ? url.replaceFirst('http://', 'https://')
        : url;
  }
}
