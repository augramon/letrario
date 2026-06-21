/// Constantes globais do aplicativo.
///
/// O nome do app fica centralizado aqui para facilitar a troca futura.
class AppConstants {
  AppConstants._();

  /// Nome do aplicativo. Altere apenas aqui.
  static const String appName = 'Letrario';

  /// Slogan curto usado em telas como a Splash.
  static const String appTagline = 'Suas leituras, organizadas.';

  /// Versão exibida na tela "Sobre".
  static const String appVersion = '1.0.0';

  /// Limites de conteúdo usados em formulários.
  static const int minPasswordLength = 8;
  static const int maxReviewTitleLength = 120;
  static const int maxReviewTextLength = 5000;

  /// Tempo de debounce padrão para a busca (ms).
  static const int searchDebounceMs = 450;

  /// Links institucionais (placeholders para o MVP).
  static const String termsUrl = 'https://example.com/terms';
  static const String privacyUrl = 'https://example.com/privacy';
}
