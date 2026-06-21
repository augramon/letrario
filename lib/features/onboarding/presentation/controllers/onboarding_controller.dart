import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';

/// Indica se o onboarding já foi concluído (persistido localmente).
class OnboardingController extends Notifier<bool> {
  @override
  bool build() => ref.read(preferencesServiceProvider).onboardingDone;

  Future<void> complete() async {
    await ref.read(preferencesServiceProvider).setOnboardingDone(true);
    state = true;
  }
}

final onboardingCompletedProvider =
    NotifierProvider<OnboardingController, bool>(OnboardingController.new);
