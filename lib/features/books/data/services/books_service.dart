import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';

/// Operações de baixo nível contra a Google Books API.
class BooksService {
  BooksService(this._dio);

  final Dio _dio;

  /// Busca volumes pela [query], retornando a lista bruta de `items`.
  ///
  /// [startIndex] permite paginação; [cancelToken] aborta a requisição quando
  /// o termo de busca muda antes da resposta chegar.
  Future<List<Map<String, dynamic>>> searchVolumes(
    String query, {
    int startIndex = 0,
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.volumesPath,
      queryParameters: {
        'q': query,
        'maxResults': ApiConstants.searchPageSize,
        'startIndex': startIndex,
        'printType': 'books',
        // Prioriza edições em português (app PT-BR), reduzindo traduções e
        // versões em outros idiomas no meio dos resultados.
        if (ApiConstants.languageRestriction.isNotEmpty)
          'langRestrict': ApiConstants.languageRestriction,
      },
      cancelToken: cancelToken,
    );

    final items = (response.data?['items'] as List?) ?? const [];
    return items.cast<Map<String, dynamic>>();
  }
}
