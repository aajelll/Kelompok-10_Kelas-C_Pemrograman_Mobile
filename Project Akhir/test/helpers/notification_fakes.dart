import 'package:voca/features/notification/services/reminder_scheduler.dart';
import 'package:voca/features/notification/services/reminder_store.dart';

/// Penjadwal pengingat palsu (tanpa plugin).
class FakeReminderScheduler implements ReminderScheduler {
  bool granted = true;
  bool failSchedule = false;
  final scheduled = <String>[];
  int cancelCount = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => granted;

  @override
  Future<void> schedule(int hour, int minute) async {
    if (failSchedule) throw Exception('gagal menjadwalkan');
    scheduled.add('$hour:$minute');
  }

  @override
  Future<void> cancel() async => cancelCount++;
}

/// Penyimpanan pengaturan pengingat di memori, terpisah per UID.
class InMemoryReminderStore implements ReminderStore {
  final data = <String, ReminderSettings>{};
  bool failLoad = false;
  bool failSave = false;

  @override
  Future<ReminderSettings> load(String uid) async {
    if (failLoad) throw Exception('gagal memuat');
    return data[uid] ?? const ReminderSettings();
  }

  @override
  Future<void> save(String uid, ReminderSettings s) async {
    if (failSave) throw Exception('gagal menyimpan');
    data[uid] = s;
  }
}