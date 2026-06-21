import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Acesso a preferências locais (onboarding e tema).
///
/// Recebe uma instância já inicializada de [SharedPreferences] para permitir
/// leituras síncronas (usadas no redirect do roteador e no tema inicial).
class PreferencesService {
  PreferencesService(this._prefs);

  final SharedPreferences _prefs;

  static const String _kOnboardingDone = 'onboarding_done';
  static const String _kThemeMode = 'theme_mode';

  /// Cria o serviço carregando o [SharedPreferences].
  static Future<PreferencesService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferencesService(prefs);
  }

  // ----- Onboarding -----

  bool get onboardingDone => _prefs.getBool(_kOnboardingDone) ?? false;

  Future<void> setOnboardingDone(bool value) {
    return _prefs.setBool(_kOnboardingDone, value);
  }

  // ----- Tema -----

  ThemeMode get themeMode {
    final raw = _prefs.getString(_kThemeMode);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) {
    final raw = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    return _prefs.setString(_kThemeMode, raw);
  }
}
