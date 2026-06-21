/// Caminhos e nomes de rotas, centralizados.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  static const String home = '/home';
  static const String search = '/search';
  static const String library = '/library';
  static const String reviews = '/reviews';
  static const String profile = '/profile';
  static const String settings = '/settings';

  /// Detalhes do livro: `/book/:bookId`.
  static const String book = '/book';
  static String bookDetails(String bookId) => '$book/$bookId';
}
