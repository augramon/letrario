import 'package:book_review/core/constants/firestore_constants.dart';
import 'package:book_review/features/authentication/domain/models/app_user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppUser', () {
    test('firstName extrai o primeiro nome', () {
      const user = AppUser(id: '1', name: 'Ana Maria Souza', email: 'a@b.com');
      expect(user.firstName, 'Ana');
    });

    test('initials gera até duas letras maiúsculas', () {
      const single = AppUser(id: '1', name: 'ana', email: 'a@b.com');
      const full = AppUser(id: '2', name: 'ana maria souza', email: 'a@b.com');
      const empty = AppUser(id: '3', name: '', email: 'a@b.com');
      expect(single.initials, 'A');
      expect(full.initials, 'AS');
      expect(empty.initials, '?');
    });

    test('fromJson trata campos ausentes com segurança', () {
      final user = AppUser.fromJson('uid-1', const {});
      expect(user.id, 'uid-1');
      expect(user.name, '');
      expect(user.email, '');
      expect(user.photoUrl, isNull);
      expect(user.createdAt, isNull);
    });

    test('fromJson lê campos presentes', () {
      final user = AppUser.fromJson('uid-2', const {
        FirestoreConstants.fieldName: 'João',
        FirestoreConstants.fieldEmail: 'joao@ex.com',
        FirestoreConstants.fieldPhotoUrl: 'http://x/y.png',
      });
      expect(user.name, 'João');
      expect(user.email, 'joao@ex.com');
      expect(user.photoUrl, 'http://x/y.png');
    });

    test('copyWith preserva id e email e atualiza nome', () {
      const user = AppUser(id: '1', name: 'Antigo', email: 'a@b.com');
      final updated = user.copyWith(name: 'Novo');
      expect(updated.id, '1');
      expect(updated.email, 'a@b.com');
      expect(updated.name, 'Novo');
    });

    test('toFirestore inclui createdAt apenas na criação', () {
      const user = AppUser(id: '1', name: 'Ana', email: 'a@b.com');
      final create = user.toFirestore(includeCreatedAt: true);
      final update = user.toFirestore();
      expect(create.containsKey(FirestoreConstants.fieldCreatedAt), isTrue);
      expect(update.containsKey(FirestoreConstants.fieldCreatedAt), isFalse);
      expect(update.containsKey(FirestoreConstants.fieldUpdatedAt), isTrue);
    });
  });
}
