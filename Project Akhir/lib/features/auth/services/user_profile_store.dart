import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../shared/services/firestore_paths.dart';

/// Penyimpanan profil pengguna (nama, email, dan foto).
abstract interface class UserProfileStore {
  Future<void> save(
    String uid, {
    required String displayName,
    required String email,
  });

  Future<void> savePhoto(String uid, String photoBase64);

  Future<String?> loadPhoto(String uid);
}

/// Lokasi: users/{uid}, field displayName, email, dan photoBase64. Memakai merge
/// agar field lain di dokumen yang sama (token, pengaturan pengingat) tidak terhapus.
class FirestoreUserProfileStore implements UserProfileStore {
  @override
  Future<void> save(
    String uid, {
    required String displayName,
    required String email,
  }) =>
      FirestorePaths.user(uid).set(
        {'displayName': displayName, 'email': email},
        SetOptions(merge: true),
      );

  @override
  Future<void> savePhoto(String uid, String photoBase64) =>
      FirestorePaths.user(uid).set(
        {'photoBase64': photoBase64},
        SetOptions(merge: true),
      );

  @override
  Future<String?> loadPhoto(String uid) async {
    final doc = await FirestorePaths.user(uid).get();
    final data = doc.data();
    if (data == null) return null;
    final raw = data['photoBase64'];
    return raw is String && raw.isNotEmpty ? raw : null;
  }
}