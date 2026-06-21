import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'app_exception.dart';

/// Converte exceções técnicas em [AppException] com mensagens amigáveis.
///
/// Nunca expõe detalhes internos ao usuário; mensagens ficam centralizadas
/// aqui para manter consistência.
class ErrorHandler {
  ErrorHandler._();

  /// Mensagem genérica de fallback.
  static const String _generic =
      'Algo deu errado. Tente novamente em instantes.';

  /// Traduz qualquer erro em [AppException].
  static AppException handle(Object error) {
    if (error is AppException) return error;
    if (error is FirebaseAuthException) return _auth(error);
    if (error is FirebaseException) return _firebase(error);
    if (error is DioException) return _dio(error);
    return AppException(_generic, cause: error);
  }

  static AuthException _auth(FirebaseAuthException e) {
    final message = switch (e.code) {
      'invalid-email' => 'E-mail inválido.',
      'user-disabled' => 'Esta conta foi desativada.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => 'E-mail ou senha incorretos.',
      'email-already-in-use' => 'Este e-mail já está em uso.',
      'weak-password' => 'A senha é muito fraca. Use ao menos 8 caracteres.',
      'operation-not-allowed' =>
        'Login por e-mail/senha não está habilitado no servidor.',
      'configuration-not-found' =>
        'Autenticação ainda não foi configurada no servidor.',
      'too-many-requests' =>
        'Muitas tentativas. Aguarde um momento e tente de novo.',
      'requires-recent-login' =>
        'Por segurança, entre novamente para concluir esta ação.',
      'network-request-failed' =>
        'Sem conexão com a internet. Verifique sua rede.',
      _ => _generic,
    };
    return AuthException(message, code: e.code, cause: e);
  }

  static DataException _firebase(FirebaseException e) {
    final message = switch (e.code) {
      'permission-denied' => 'Você não tem permissão para esta ação.',
      'unavailable' => 'Serviço temporariamente indisponível. Tente novamente.',
      'not-found' => 'Conteúdo não encontrado.',
      _ => _generic,
    };
    return DataException(message, code: e.code, cause: e);
  }

  static NetworkException _dio(DioException e) {
    final message = switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout =>
        'A conexão demorou demais. Verifique sua internet.',
      DioExceptionType.connectionError =>
        'Sem conexão com a internet. Verifique sua rede.',
      DioExceptionType.badResponse => _httpStatus(e.response?.statusCode),
      DioExceptionType.cancel => 'Requisição cancelada.',
      _ => 'Não foi possível concluir a busca. Tente novamente.',
    };
    return NetworkException(
      message,
      code: '${e.response?.statusCode}',
      cause: e,
    );
  }

  static String _httpStatus(int? status) {
    return switch (status) {
      400 => 'Busca inválida. Revise os termos e tente de novo.',
      401 || 403 => 'Acesso negado pela API de livros.',
      429 => 'Limite de buscas atingido. Aguarde um pouco.',
      final s? when s >= 500 =>
        'O serviço de livros está instável. Tente mais tarde.',
      _ => 'Não foi possível concluir a busca. Tente novamente.',
    };
  }
}
