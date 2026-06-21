import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_constants.dart';
import '../../../../core/utils/date_formatter.dart';

/// Usuário do aplicativo, persistido em `users/{uid}`.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Primeiro nome, usado em saudações.
  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  /// Iniciais para o avatar (até 2 letras).
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  AppUser copyWith({String? name, String? photoUrl, DateTime? updatedAt}) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // ----- Serialização -----

  factory AppUser.fromJson(String id, Map<String, dynamic> json) {
    return AppUser(
      id: id,
      name: (json[FirestoreConstants.fieldName] as String?) ?? '',
      email: (json[FirestoreConstants.fieldEmail] as String?) ?? '',
      photoUrl: json[FirestoreConstants.fieldPhotoUrl] as String?,
      createdAt: DateFormatter.fromFirestore(
        json[FirestoreConstants.fieldCreatedAt],
      ),
      updatedAt: DateFormatter.fromFirestore(
        json[FirestoreConstants.fieldUpdatedAt],
      ),
    );
  }

  factory AppUser.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    return AppUser.fromJson(doc.id, doc.data() ?? const {});
  }

  /// Mapa para escrita no Firestore. [includeCreatedAt] em criação.
  Map<String, dynamic> toFirestore({bool includeCreatedAt = false}) {
    return {
      FirestoreConstants.fieldName: name,
      FirestoreConstants.fieldEmail: email,
      FirestoreConstants.fieldPhotoUrl: photoUrl,
      if (includeCreatedAt)
        FirestoreConstants.fieldCreatedAt: FieldValue.serverTimestamp(),
      FirestoreConstants.fieldUpdatedAt: FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toJson() {
    return {
      FirestoreConstants.fieldName: name,
      FirestoreConstants.fieldEmail: email,
      FirestoreConstants.fieldPhotoUrl: photoUrl,
      FirestoreConstants.fieldCreatedAt: DateFormatter.toFirestore(createdAt),
      FirestoreConstants.fieldUpdatedAt: DateFormatter.toFirestore(updatedAt),
    };
  }

  @override
  bool operator ==(Object other) =>
      other is AppUser &&
      other.id == id &&
      other.name == name &&
      other.email == email &&
      other.photoUrl == photoUrl;

  @override
  int get hashCode => Object.hash(id, name, email, photoUrl);
}
