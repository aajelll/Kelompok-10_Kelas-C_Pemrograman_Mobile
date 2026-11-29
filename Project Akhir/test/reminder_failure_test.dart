import 'package:flutter_test/flutter_test.dart';
import 'package:voca/features/notification/providers/reminder_provider.dart';
import 'package:voca/features/notification/services/reminder_store.dart';

import 'helpers/notification_fakes.dart';

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeReminderScheduler scheduler;
  late InMemoryReminderStore store;
  late ReminderProvider provider;

  setUp(() {
    scheduler = FakeReminderScheduler();
    store = InMemoryReminderStore();
    provider = ReminderProvider(scheduler, store);
  });

  tearDown(() => provider.dispose());

  Future<void> login([String uid = 'u1']) async {
    provider.updateUser(uid);
    await _settle();
  }

  test('ganti akun: jadwal akun lama dibatalkan, pengaturan akun baru dimuat',
      () async {
    store.data['A'] =
        const ReminderSettings(enabled: true, hour: 6, minute: 0);
    await login('A');
    expect(provider.enabled, isTrue);
    expect(scheduler.scheduled, ['6:0']);

    await login('B'); // akun B belum pernah mengatur pengingat

    expect(scheduler.cancelCount, 1);
    expect(provider.enabled, isFalse);
    expect(provider.settings.timeLabel, '19:00');
    expect(scheduler.scheduled, ['6:0']); // tidak ada jadwal untuk B
  });

  test('gagal menyimpan saat mengaktifkan: jadwal dikembalikan, error tampil',
      () async {
    await login();
    store.failSave = true;

    await provider.setEnabled(true);

    expect(provider.enabled, isFalse);
    expect(provider.error, contains('gagal disimpan'));
    expect(provider.busy, isFalse);
    expect(scheduler.scheduled, ['19:0']); // sempat dijadwalkan
    expect(scheduler.cancelCount, 1); // lalu dibatalkan kembali
  });

  test('gagal menjadwalkan: tidak aktif dan tidak ada yang tersimpan',
      () async {
    await login();
    scheduler.failSchedule = true;

    await provider.setEnabled(true);

    expect(provider.enabled, isFalse);
    expect(provider.error, isNotNull);
    expect(store.data, isEmpty);
  });

  test('gagal menyimpan jam saat aktif: jam lama dipertahankan dan dijadwal ulang',
      () async {
    store.data['u1'] =
        const ReminderSettings(enabled: true, hour: 7, minute: 30);
    await login();
    store.failSave = true;

    await provider.setTime(8, 0);

    expect(provider.settings.timeLabel, '07:30');
    expect(provider.error, isNotNull);
    expect(scheduler.scheduled, ['7:30', '8:0', '7:30']);
  });

  test('gagal memuat: error tampil dan pengingat tetap nonaktif', () async {
    store.failLoad = true;

    await login();

    expect(provider.error, contains('gagal dimuat'));
    expect(provider.enabled, isFalse);
  });
}