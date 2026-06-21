import 'package:dio/dio.dart';

import '../constants/api_constants.dart';

/// Cria e configura a instância [Dio] usada para a Google Books API.
///
/// A chave da API (quando informada via `--dart-define`) é anexada como
/// query parameter padrão. Sem chave, as requisições seguem públicas.
class DioClient {
  DioClient._();

  static Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.booksBaseUrl,
        connectTimeout: const Duration(
          milliseconds: ApiConstants.connectTimeoutMs,
        ),
        receiveTimeout: const Duration(
          milliseconds: ApiConstants.receiveTimeoutMs,
        ),
        responseType: ResponseType.json,
        queryParameters: {
          if (ApiConstants.hasApiKey) 'key': ApiConstants.googleBooksApiKey,
        },
      ),
    );
    return dio;
  }
}
