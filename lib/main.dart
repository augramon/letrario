import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/app.dart';
import 'core/providers.dart';
import 'core/services/preferences_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Localização de datas em português.
  await initializeDateFormatting('pt_BR', null);

  // Preferências locais (leituras síncronas para tema e roteador).
  final preferences = await PreferencesService.create();

  // Inicializa o Firebase. Se ainda não estiver configurado, o app continua
  // e a Splash exibe instruções, em vez de quebrar.
  String? firebaseInitError;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error) {
    firebaseInitError =
        'Firebase não configurado.\nRode `flutterfire configure` '
        '(veja o README).';
    debugPrint('Falha ao inicializar o Firebase: $error');
  }

  runApp(
    ProviderScope(
      overrides: [
        preferencesServiceProvider.overrideWithValue(preferences),
        firebaseInitErrorProvider.overrideWithValue(firebaseInitError),
      ],
      child: const LetrarioApp(),
    ),
  );
}
