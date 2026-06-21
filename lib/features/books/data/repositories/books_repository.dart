import 'package:dio/dio.dart';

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
    int startIndex = 0,
    CancelToken? cancelToken,
  }) async {
    try {
      final volumes = await _service.searchVolumes(
        query,
        startIndex: startIndex,
        cancelToken: cancelToken,
      );
      // Mantém apenas livros oficialmente publicados (com ISBN registrado),
      // descartando digitalizações e entradas sem procedência.
      return volumes
          .map(Book.fromVolume)
          .where((book) => book.hasIsbn)
          .toList();
    } catch (error) {
      throw ErrorHandler.handle(error);
    }
  }
}
