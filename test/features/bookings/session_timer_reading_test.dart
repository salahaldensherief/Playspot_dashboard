import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/room_session_timer.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/session_clock_host.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:play_spot_dashboard/features/bookings/domain/services/session_timer_reading.dart';
import 'package:play_spot_dashboard/features/bookings/data/models/booking_model.dart';

void main() {
  final now = DateTime.utc(2026, 11, 11, 12);
  Booking fixed({
    String end = '13:00',
    DateTime? utcEnd,
    Duration offset = Duration.zero,
  }) => Booking(
    id: 'test',
    userId: 'u',
    loungeId: 'l',
    roomId: 'r',
    date: DateTime(2026, 11, 11),
    startTime: '11:00',
    endTime: end,
    scheduledStartUtc: now.subtract(const Duration(hours: 1)),
    scheduledEndUtc: utcEnd ?? now.add(const Duration(minutes: 45)),
    status: BookingStatus.inProgress,
    totalPrice: 100,
    serverClockOffset: offset,
  );
  test('fixed remaining and overdue both positive with explicit mode', () {
    final b = fixed();
    expect(SessionTimerReading.at(b, now).text, '45:00');
    final overdue = SessionTimerReading.at(
      b,
      now.add(const Duration(hours: 1)),
    );
    expect(overdue.kind, SessionTimerKind.overtime);
    expect(overdue.text, '15:00');
    expect(b.status, BookingStatus.inProgress);
    expect(b.totalPrice, 100);
  });
  test('zero is remaining zero and large overtime has no negative sign', () {
    expect(SessionTimerReading.at(fixed(utcEnd: now), now).text, '00:00');
    expect(
      SessionTimerReading.at(
        fixed(utcEnd: now.subtract(const Duration(hours: 20))),
        now,
      ).text,
      '20:00:00',
    );
  });
  test(
    'Open Time starts from authoritative timestamp and never scheduled expiry',
    () {
      final b = fixed().copyWith(
        isOpenTime: true,
        openTimeStartedAt: now.subtract(const Duration(minutes: 30)),
      );
      expect(SessionTimerReading.at(b, now).kind, SessionTimerKind.elapsed);
      expect(SessionTimerReading.at(b, now).text, '30:00');
      expect(
        SessionTimerReading.at(b, now.add(const Duration(hours: 5))).text,
        '05:30:00',
      );
      expect(
        SessionTimerReading.at(
          b.copyWith(openTimeEndedAt: now),
          now.add(const Duration(hours: 3)),
        ).text,
        '30:00',
      );
    },
  );
  test(
    'missing open timestamp is unavailable, future starts do not count backward',
    () {
      expect(
        SessionTimerReading.at(fixed().copyWith(isOpenTime: true), now).kind,
        SessionTimerKind.unavailable,
      );
      expect(
        SessionTimerReading.at(
          fixed().copyWith(
            isOpenTime: true,
            openTimeStartedAt: now.add(const Duration(minutes: 10)),
          ),
          now,
        ).text,
        '00:00',
      );
    },
  );
  test('server clock offset corrects a device five hours ahead', () {
    final b = fixed(offset: const Duration(hours: -5));
    expect(
      SessionTimerReading.at(b, now.add(const Duration(hours: 5))).text,
      '45:00',
    );
    expect(
      b.copyWith(totalPrice: 60).serverClockOffset,
      const Duration(hours: -5),
    );
  });
  test(
    'UTC timestamp offsets and midnight rollover represent the same instant',
    () {
      final json = {
        'id': 'test',
        'date': '2026-11-11',
        'start_time': '23:30',
        'end_time': '00:30',
        'scheduled_start_utc': '2026-11-11T23:30:00+02:00',
        'scheduled_end_utc': '2026-11-12T00:30:00+02:00',
        'status': 'in_progress',
        'is_open_time': false,
        'total_price': 100,
      };
      final b = BookingModel.fromJson(json);
      expect(
        SessionTimerReading.at(b, DateTime.utc(2026, 11, 11, 22)).text,
        '30:00',
      );
    },
  );
  test('invalid legacy end does not normalize to invented midnight', () {
    final b = Booking(
      id: 'bad',
      userId: 'u',
      loungeId: 'l',
      roomId: 'r',
      date: DateTime(2026, 11, 11),
      startTime: 'bad',
      endTime: '99:99',
      status: BookingStatus.inProgress,
      totalPrice: 0,
    );
    expect(SessionTimerReading.at(b, now).kind, SessionTimerKind.unavailable);
  });
  test('impossible calendar dates do not normalize into a live session', () {
    final b = BookingModel.fromJson({
      'id': 'bad',
      'date': '2026-02-30',
      'start_time': '11:00',
      'end_time': '12:00',
      'status': 'in_progress',
    });
    expect(SessionTimerReading.at(b, now).kind, SessionTimerKind.unavailable);
  });
  test('missing RPC schedule is unavailable instead of using today', () {
    final b = BookingModel.fromJson({
      'id': 'missing',
      'status': 'in_progress',
      'start_time': '11:00',
      'end_time': '12:00',
    });
    expect(SessionTimerReading.at(b, now).kind, SessionTimerKind.unavailable);
  });
  for (final open in [false, true]) {
    testWidgets(
      open
          ? 'native elapsed timer is nonnegative'
          : 'native overtime timer is nonnegative',
      (tester) async {
        final b = open
            ? fixed().copyWith(
                isOpenTime: true,
                openTimeStartedAt: now.subtract(const Duration(minutes: 30)),
              )
            : fixed(utcEnd: now.subtract(const Duration(hours: 20)));
        await tester.pumpWidget(
          MaterialApp(
            home: SessionClockHost(
              clock: () => now,
              child: RoomSessionTimer(booking: b),
            ),
          ),
        );
        await tester.pump();
        expect(find.text(open ? '30:00' : '20:00:00'), findsOneWidget);
        expect(find.textContaining('-20:'), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
  test('RPC Open Time fields and pricing snapshot survive decoding', () {
    final b = BookingModel.fromJson({
      'id': 'open',
      'date': '2026-11-11',
      'start_time': '11:00',
      'end_time': '12:00',
      'is_open_time': true,
      'open_time_started_at': '2026-11-11T11:30:00Z',
      'open_time_closed_at': null,
      'open_time_pricing_snapshot': {'hourly_rate': 60},
      'status': 'in_progress',
      'server_now_utc': DateTime.now().toUtc().toIso8601String(),
    });
    expect(b.isOpenEnded, true);
    expect(b.openTimePricingSnapshot['hourly_rate'], 60);
    expect(b.serverClockOffset.inSeconds.abs(), lessThan(2));
    expect(
      SessionTimerReading.at(b, now).duration.inSeconds,
      inInclusiveRange(1799, 1800),
    );
  });
}
