/// Exceção de domínio do aplicativo.
///
/// Carrega sempre uma [message] já pronta para ser exibida ao usuário,
/// evitando que detalhes técnicos vazem para a interface.
class AppException implements Exception {
  const AppException(this.message, {this.code, this.cause});

  /// Mensagem amigável, em português, segura para exibir na UI.
  final String message;

  /// Código opcional (ex.: código de erro do Firebase) para diagnóstico.
  final String? code;

  /// Causa original (não deve ser exibida ao usuário).
  final Object? cause;

  @override
  String toString() => 'AppException(code: $code, message: $message)';
}

/// Erros relacionados a autenticação.
class AuthException extends AppException {
  const AuthException(super.message, {super.code, super.cause});
}

/// Erros relacionados a rede/API.
class NetworkException extends AppException {
  const NetworkException(super.message, {super.code, super.cause});
}

/// Erros relacionados a persistência (Firestore).
class DataException extends AppException {
  const DataException(super.message, {super.code, super.cause});
}
