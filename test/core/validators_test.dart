import 'package:book_review/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.email', () {
    test('rejeita vazio', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email(null), isNotNull);
    });

    test('rejeita formato inválido', () {
      expect(Validators.email('foo'), isNotNull);
      expect(Validators.email('foo@bar'), isNotNull);
      expect(Validators.email('foo@@bar.com'), isNotNull);
    });

    test('aceita e-mail válido', () {
      expect(Validators.email('user@example.com'), isNull);
      expect(Validators.email(' user.name+tag@sub.dominio.com '), isNull);
    });
  });

  group('Validators.password (cadastro)', () {
    test('rejeita vazio e curto', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password('1234567'), isNotNull);
    });

    test('aceita 8+ caracteres', () {
      expect(Validators.password('12345678'), isNull);
    });
  });

  group('Validators.confirmPassword', () {
    test('rejeita quando diferente', () {
      expect(Validators.confirmPassword('abc12345', 'xyz12345'), isNotNull);
    });

    test('aceita quando igual', () {
      expect(Validators.confirmPassword('abc12345', 'abc12345'), isNull);
    });
  });

  group('Validators.name', () {
    test('rejeita vazio e muito curto', () {
      expect(Validators.name(''), isNotNull);
      expect(Validators.name('A'), isNotNull);
    });

    test('aceita nome válido', () {
      expect(Validators.name('Ana Maria'), isNull);
    });
  });
}
