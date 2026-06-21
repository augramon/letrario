import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/authentication/presentation/controllers/auth_controller.dart';
import '../features/authentication/presentation/pages/forgot_password_page.dart';
import '../features/authentication/presentation/pages/login_page.dart';
import '../features/authentication/presentation/pages/register_page.dart';
import '../features/library/presentation/pages/library_page.dart';
import '../features/books/presentation/pages/home_page.dart';
import '../features/books/presentation/pages/search_page.dart';
import '../features/onboarding/presentation/controllers/onboarding_controller.dart';
import '../features/onboarding/presentation/pages/onboarding_page.dart';
import '../features/onboarding/presentation/pages/splash_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import '../features/profile/presentation/pages/settings_page.dart';
import '../features/shell/home_shell.dart';
import 'routes.dart';

/// Escuta auth + onboarding e calcula os redirecionamentos do app.
class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this._ref) {
    _ref.listen(authStateChangesProvider, (_, _) => notifyListeners());
    _ref.listen(onboardingCompletedProvider, (_, _) => notifyListeners());
  }

  final Ref _ref;

  String? redirect(BuildContext context, GoRouterState state) {
    final onboardingDone = _ref.read(onboardingCompletedProvider);
    final authState = _ref.read(authStateChangesProvider);
    final location = state.matchedLocation;

    // Aguarda o primeiro evento do estado de autenticação na Splash.
    if (authState.isLoading || authState.hasError) {
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    }

    final loggedIn = authState.value != null;
    final atOnboarding = location == AppRoutes.onboarding;
    final atAuth =
        location == AppRoutes.login ||
        location == AppRoutes.register ||
        location == AppRoutes.forgotPassword;
    final atSplash = location == AppRoutes.splash;

    // 1. Onboarding ainda não concluído.
    if (!onboardingDone) {
      return atOnboarding ? null : AppRoutes.onboarding;
    }

    // 2. Não autenticado: só pode ficar nas telas de auth.
    if (!loggedIn) {
      return atAuth ? null : AppRoutes.login;
    }

    // 3. Autenticado: sai de splash/onboarding/auth para a home.
    if (atSplash || atOnboarding || atAuth) {
      return AppRoutes.home;
    }
    return null;
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = RouterNotifier(ref);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: notifier,
    redirect: notifier.redirect,
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashPage()),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, _) => const OnboardingPage(),
      ),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginPage()),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, _) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, _) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, _) => const SettingsPage(),
      ),
      // Abas com estado preservado.
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) =>
            HomeShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, _) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.search,
                builder: (_, _) => const SearchPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.library,
                builder: (_, _) => const LibraryPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (_, _) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
