import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/errors/error_handler.dart';
import '../../domain/models/app_user.dart';
import '../services/auth_service.dart';

/// Camada de aplicação para autenticação.
///
/// Expõe operações de alto nível e converte qualquer falha em [AppException]
/// (via [ErrorHandler]), para que a UI nunca receba erros técnicos.
class AuthRepository {
  AuthRepository(this._service);

  final AuthService _service;

  User? get currentUser => _service.currentUser;

  Stream<User?> authStateChanges() => _service.authStateChanges();

  Stream<AppUser?> watchUser(String uid) => _service.watchUser(uid);

  Future<void> signIn({required String email, required String password}) {
    return _guard(() => _service.signIn(email: email, password: password));
  }

  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    return _guard(
      () => _service.signUp(name: name, email: email, password: password),
    );
  }

  Future<void> signOut() => _guard(_service.signOut);

  Future<void> sendPasswordResetEmail(String email) {
    return _guard(() => _service.sendPasswordResetEmail(email));
  }

  Future<void> deleteAccount({String? password}) {
    return _guard(() async {
      if (password != null && password.isNotEmpty) {
        await _service.reauthenticate(password);
      }
      await _service.deleteAccount();
    });
  }

  /// Executa [action] traduzindo exceções para [AppException].
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw ErrorHandler.handle(error);
    }
  }
}
