import 'package:flutter/foundation.dart';

import '../services/reminder_scheduler.dart';
import '../services/reminder_store.dart';

class ReminderProvider extends ChangeNotifier {
  ReminderProvider(this._scheduler, this._store);

  static const _saveFailed =
      'Pengingat gagal disimpan. Periksa koneksi lalu coba lagi.';
  static const _loadFailed =
      'Pengaturan pengingat gagal dimuat. Periksa koneksi lalu coba lagi.';

  final ReminderScheduler _scheduler;
  final ReminderStore _store;

  String? _uid;
  ReminderSettings _settings = const ReminderSettings();
  bool _busy = false;
  bool _permissionDenied = false;
  String? _error;
  bool _disposed = false;

  ReminderSettings get settings => _settings;
  bool get enabled => _settings.enabled;
  bool get busy => _busy;
  bool get permissionDenied => _permissionDenied;
  String? get error => _error;

  /// Dipanggil dari ProxyProvider saat UID berubah.
  void updateUser(String? uid) {
    if (uid == _uid) return;
    final hadUser = _uid != null;
    _uid = uid;
    _settings = const ReminderSettings();
    _permissionDenied = false;
    _error = null;

    // Keluar atau ganti akun: hentikan pengingat milik akun sebelumnya di
    // perangkat ini.
    final cleanup = hadUser ? _cancelQuietly() : null;

    if (uid != null) {
      Future.microtask(() async {
        await cleanup;
        await _load(uid);
      });
    }
  }

  bool _stale(String uid) => _disposed || _uid != uid;

  Future<void> _cancelQuietly() async {
    try {
      await _scheduler.cancel();
    } catch (_) {
      // Upaya terbaik.
    }
  }

  Future<void> _load(String uid) async {
    try {
      final loaded = await _store.load(uid);
      if (_stale(uid)) return;
      _settings = loaded;
      if (loaded.enabled) {
        await _scheduler.initialize();
        await _scheduler.schedule(loaded.hour, loaded.minute);
      }
    } catch (_) {
      if (_stale(uid)) return;
      _error = _loadFailed;
    }
    _notify();
  }

  Future<void> setEnabled(bool value) async {
    final uid = _uid;
    if (uid == null || _busy) return;
    final previous = _settings;
    _busy = true;
    _error = null;
    _notify();
    try {
      await _scheduler.initialize();
      if (value) {
        if (!await _scheduler.requestPermission()) {
          _permissionDenied = true;
          return;
        }
        _permissionDenied = false;
        await _scheduler.schedule(_settings.hour, _settings.minute);
      } else {
        await _scheduler.cancel();
      }
      final next = _settings.copyWith(enabled: value);
      await _store.save(uid, next);
      if (!_stale(uid)) _settings = next;
    } catch (_) {
      await _restoreSchedule(previous);
      if (!_stale(uid)) _error = _saveFailed;
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<void> setTime(int hour, int minute) async {
    final uid = _uid;
    if (uid == null || _busy) return;
    final previous = _settings;
    _busy = true;
    _error = null;
    _notify();
    try {
      final next = _settings.copyWith(hour: hour, minute: minute);
      if (next.enabled) {
        await _scheduler.initialize();
        await _scheduler.schedule(hour, minute);
      }
      await _store.save(uid, next);
      if (!_stale(uid)) _settings = next;
    } catch (_) {
      await _restoreSchedule(previous);
      if (!_stale(uid)) _error = _saveFailed;
    } finally {
      _busy = false;
      _notify();
    }
  }

  /// Mengembalikan jadwal lokal ke keadaan sebelum perubahan yang gagal.
  Future<void> _restoreSchedule(ReminderSettings previous) async {
    try {
      if (previous.enabled) {
        await _scheduler.schedule(previous.hour, previous.minute);
      } else {
        await _scheduler.cancel();
      }
    } catch (_) {
      // Dipasang ulang dari Firestore saat login berikutnya.
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}