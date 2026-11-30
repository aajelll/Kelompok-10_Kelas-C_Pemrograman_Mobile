import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../services/user_profile_store.dart';

/// Status login pengguna. Sumber UID untuk seluruh fitur (Favorites, Kuis).
class AuthProvider extends ChangeNotifier {
  AuthProvider({FirebaseAuth? auth, UserProfileStore? profileStore})
      : _auth = auth ?? FirebaseAuth.instance,
        _profileStore = profileStore ?? FirestoreUserProfileStore() {
    _user = _auth.currentUser;
    if (_user != null) {
      unawaited(_loadPhoto(_user!.uid));
    }
    _subscription = _auth.userChanges().listen((user) {
      _user = user;
      _initialized = true;
      if (user != null) {
        unawaited(_loadPhoto(user.uid));
      } else {
        _photoBytes = null;
      }
      notifyListeners();
    });
  }

  final FirebaseAuth _auth;
  final UserProfileStore _profileStore;
  late final StreamSubscription<User?> _subscription;

  User? _user;
  bool _initialized = false;
  bool _isLoading = false;
  String? _errorMessage;
  Uint8List? _photoBytes;

  User? get user => _user;
  String? get uid => _user?.uid;
  bool get isLoggedIn => _user != null;
  bool get initialized => _initialized;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Uint8List? get photoBytes => _photoBytes;

  String get displayName {
    final name = _user?.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    return _user?.email?.split('@').first ?? '';
  }

  String get email => _user?.email ?? '';

  String? get photoUrl => _user?.photoURL;

  Future<bool> login(String email, String password) => _run(() async {
        await _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        unawaited(_syncProfile());
      });

  Future<bool> register(String name, String email, String password) =>
      _run(() async {
        final credential = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        await credential.user?.updateDisplayName(name.trim());
        await credential.user?.reload();
        _user = _auth.currentUser;
        unawaited(_syncProfile());
      });

  /// Update nama tampilan pengguna.
  Future<bool> updateDisplayName(String name) => _run(() async {
        await _auth.currentUser?.updateDisplayName(name.trim());
        await _auth.currentUser?.reload();
        _user = _auth.currentUser;
        unawaited(_syncProfile());
      });

  /// Update email pengguna (memerlukan re-autentikasi).
  Future<bool> updateEmail(String newEmail, String currentPassword) =>
      _run(() async {
        final user = _auth.currentUser;
        if (user == null || user.email == null) return;
        // Re-autentikasi dulu
        final cred = EmailAuthProvider.credential(
          email: user.email!,
          password: currentPassword,
        );
        await user.reauthenticateWithCredential(cred);
        await user.verifyBeforeUpdateEmail(newEmail.trim());
      });

  /// Simpan foto profil ke Firebase Firestore.
  Future<bool> updateProfilePhoto(Uint8List bytes) => _run(() async {
        final user = _auth.currentUser;
        if (user == null) return;
        final encoded = base64Encode(bytes);
        await _profileStore.savePhoto(user.uid, encoded);
        _photoBytes = bytes;
      });

  Future<void> _loadPhoto(String uid) async {
    try {
      final raw = await _profileStore.loadPhoto(uid);
      if (raw != null) {
        _photoBytes = base64Decode(raw);
        notifyListeners();
      }
    } catch (_) {}
  }

  /// Update password pengguna (memerlukan re-autentikasi).
  Future<bool> updatePassword(String currentPassword, String newPassword) =>
      _run(() async {
        final user = _auth.currentUser;
        if (user == null || user.email == null) return;
        final cred = EmailAuthProvider.credential(
          email: user.email!,
          password: currentPassword,
        );
        await user.reauthenticateWithCredential(cred);
        await user.updatePassword(newPassword);
      });

  Future<void> logout() => _auth.signOut();

  Future<void> _syncProfile() async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      await _profileStore.save(
        user.uid,
        displayName: _nameOf(user),
        email: user.email ?? '',
      );
    } catch (_) {}
  }

  String _nameOf(User user) {
    final name = user.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    return user.email?.split('@').first ?? '';
  }

  Future<bool> _run(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _messageFor(e);
      return false;
    } catch (_) {
      _errorMessage = 'Terjadi kesalahan. Coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _messageFor(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'user-disabled':
        return 'Akun ini dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      case 'operation-not-allowed':
        return 'Login email belum diaktifkan di Firebase Console.';
      default:
        return 'Gagal (${e.code}). Coba lagi.';
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
