import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'network/dio_client.dart';
import 'services/preferences_service.dart';

/// Serviço de preferências locais.
///
/// É sobrescrito em `main()` com uma instância já inicializada, permitindo
/// leituras síncronas (tema inicial e redirect do roteador).
final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  throw UnimplementedError(
    'preferencesServiceProvider deve ser sobrescrito em main().',
  );
});

/// Mensagem de erro caso o Firebase não tenha sido inicializado.
///
/// `null` quando o Firebase iniciou normalmente. É sobrescrito em `main()`.
final firebaseInitErrorProvider = Provider<String?>((ref) => null);

/// Instância única de [Dio] para a Google Books API.
final dioProvider = Provider<Dio>((ref) {
  final dio = DioClient.create();
  ref.onDispose(dio.close);
  return dio;
});

/// Instância do Firebase Authentication.
final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

/// Instância do Cloud Firestore.
final firebaseFirestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);
