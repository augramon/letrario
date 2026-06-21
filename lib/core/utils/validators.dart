import '../constants/app_constants.dart';

/// Validações de formulários, reutilizáveis e testáveis.
///
/// Cada método retorna `null` quando o valor é válido, ou uma mensagem de
/// erro em português quando inválido (assinatura compatível com
/// `TextFormField.validator`).
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[\w.\-+]+@([\w\-]+\.)+[\w\-]{2,}$',
  );

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Informe seu nome.';
    if (v.length < 2) return 'Nome muito curto.';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Informe seu e-mail.';
    if (!_emailRegex.hasMatch(v)) return 'E-mail inválido.';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Informe sua senha.';
    if (v.length < AppConstants.minPasswordLength) {
      return 'A senha deve ter ao menos ${AppConstants.minPasswordLength} caracteres.';
    }
    return null;
  }

  /// Senha em telas de login (não exige tamanho mínimo, apenas presença).
  static String? loginPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Informe sua senha.';
    return null;
  }

  static String? confirmPassword(String? value, String? original) {
    final v = value ?? '';
    if (v.isEmpty) return 'Confirme sua senha.';
    if (v != original) return 'As senhas não coincidem.';
    return null;
  }

  static String? reviewTitle(String? value) {
    final v = value ?? '';
    if (v.length > AppConstants.maxReviewTitleLength) {
      return 'Máximo de ${AppConstants.maxReviewTitleLength} caracteres.';
    }
    return null;
  }

  static String? reviewText(String? value) {
    final v = value ?? '';
    if (v.length > AppConstants.maxReviewTextLength) {
      return 'Máximo de ${AppConstants.maxReviewTextLength} caracteres.';
    }
    return null;
  }
}
