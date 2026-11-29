import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:voca/features/notification/services/reminder_scheduler.dart';

void main() {
  setUpAll(() {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Makassar'));
  });

  test('selalu di masa depan, dalam 24 jam, dengan jam dan menit yang diminta',
      () {
    for (final (hour, minute) in [(0, 0), (7, 30), (12, 0), (19, 0), (23, 59)]) {
      final now = tz.TZDateTime.now(tz.local);

      final next = LocalReminderScheduler.nextOccurrence(hour, minute);

      expect(next.isAfter(now), isTrue, reason: '$hour:$minute');
      expect(
        next.difference(now) <= const Duration(hours: 24, minutes: 1),
        isTrue,
        reason: '$hour:$minute',
      );
      expect(next.hour, hour);
      expect(next.minute, minute);
    }
  });
}