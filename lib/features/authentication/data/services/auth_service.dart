import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/constants/firestore_constants.dart';
import '../../domain/models/app_user.dart';

/// Encapsula as operações de baixo nível do Firebase Authentication e do
/// documento de perfil no Firestore.
class AuthService {
  AuthService(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(FirestoreConstants.usersCollection);

  /// Usuário autenticado atual (ou null).
  User? get currentUser => _auth.currentUser;

  /// Stream do estado de autenticação.
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  /// Stream do documento de perfil de um usuário.
  Stream<AppUser?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AppUser.fromFirestore(doc);
    });
  }

  /// Login com e-mail e senha.
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Cria a conta no Auth e o documento de perfil no Firestore.
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = cred.user!.uid;
    final trimmedName = name.trim();

    // Mantém o displayName do Auth alinhado com o perfil.
    await cred.user!.updateDisplayName(trimmedName);

    final user = AppUser(id: uid, name: trimmedName, email: email.trim());
    await _users.doc(uid).set(user.toFirestore(includeCreatedAt: true));
    return user;
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Reautentica com a senha atual (necessário para ações sensíveis).
  Future<void> reauthenticate(String password) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw FirebaseAuthException(
        code: 'requires-recent-login',
        message: 'Sessão inválida.',
      );
    }
    final credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );
    await user.reauthenticateWithCredential(credential);
  }

  /// Exclui o documento do usuário e a conta no Authentication.
  ///
  /// As subcoleções (library/reviews) não são apagadas pelo cliente; isso
  /// deve ser feito por uma Cloud Function. Ver limitações no README.
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _users.doc(user.uid).delete();
    await user.delete();
  }
}
