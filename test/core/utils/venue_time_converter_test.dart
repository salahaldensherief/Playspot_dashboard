import 'package:flutter_test/flutter_test.dart';
import 'package:play_spot_dashboard/core/utils/venue_time_converter.dart';
import 'package:play_spot_dashboard/features/bookings/data/models/booking_model.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/booking.dart';

void main() {
  group('VenueTimeConverter — Egypt DST edges & SQL boundaries (M-07)', () {
    test(
      'April spring-forward DST edge (2026-04-24 00:00 EET -> 01:00 EEST)',
      () {
        // 2026-04-23 21:59 UTC = 2026-04-23 23:59 EET (UTC+2, pre-DST)
        final beforeStartUtc = DateTime.utc(2026, 4, 23, 21, 59);
        expect(VenueTimeConverter.isEgyptDstUtc(beforeStartUtc), isFalse);
        expect(
          VenueTimeConverter.venueOffsetForUtc(beforeStartUtc),
          const Duration(hours: 2),
        );
        final beforeWall = VenueTimeConverter.toVenueWallClock(beforeStartUtc);
        expect(beforeWall.year, 2026);
        expect(beforeWall.month, 4);
        expect(beforeWall.day, 23);
        expect(beforeWall.hour, 23);
        expect(beforeWall.minute, 59);

        // 2026-04-23 22:00 UTC = 2026-04-24 01:00 EEST (UTC+3, DST active)
        final atStartUtc = DateTime.utc(2026, 4, 23, 22, 0);
        expect(VenueTimeConverter.isEgyptDstUtc(atStartUtc), isTrue);
        expect(
          VenueTimeConverter.venueOffsetForUtc(atStartUtc),
          const Duration(hours: 3),
        );
        final atStartWall = VenueTimeConverter.toVenueWallClock(atStartUtc);
        expect(atStartWall.year, 2026);
        expect(atStartWall.month, 4);
        expect(atStartWall.day, 24);
        expect(atStartWall.hour, 1);
        expect(atStartWall.minute, 0);

        // Wall clock -> UTC across spring-forward
        expect(
          VenueTimeConverter.venueWallClockToUtc(2026, 4, 23, 23, 30),
          DateTime.utc(2026, 4, 23, 21, 30),
        );
        expect(
          VenueTimeConverter.venueWallClockToUtc(2026, 4, 24, 1, 30),
          DateTime.utc(2026, 4, 23, 22, 30),
        );
      },
    );

    test('October fall-back DST edge (2026-10-29 24:00 EEST -> 23:00 EET)', () {
      // 2026-10-29 20:59 UTC = 2026-10-29 23:59 EEST (UTC+3, still DST)
      final beforeEndUtc = DateTime.utc(2026, 10, 29, 20, 59);
      expect(VenueTimeConverter.isEgyptDstUtc(beforeEndUtc), isTrue);
      expect(
        VenueTimeConverter.venueOffsetForUtc(beforeEndUtc),
        const Duration(hours: 3),
      );
      final beforeEndWall = VenueTimeConverter.toVenueWallClock(beforeEndUtc);
      expect(beforeEndWall.day, 29);
      expect(beforeEndWall.hour, 23);
      expect(beforeEndWall.minute, 59);

      // 2026-10-29 21:00 UTC = 2026-10-29 23:00 EET (UTC+2, DST ended)
      final atEndUtc = DateTime.utc(2026, 10, 29, 21, 0);
      expect(VenueTimeConverter.isEgyptDstUtc(atEndUtc), isFalse);
      expect(
        VenueTimeConverter.venueOffsetForUtc(atEndUtc),
        const Duration(hours: 2),
      );
      final atEndWall = VenueTimeConverter.toVenueWallClock(atEndUtc);
      expect(atEndWall.day, 29);
      expect(atEndWall.hour, 23);
      expect(atEndWall.minute, 0);

      // Wall clock -> UTC across fall-back
      expect(
        VenueTimeConverter.venueWallClockToUtc(2026, 10, 29, 22, 30),
        DateTime.utc(2026, 10, 29, 19, 30),
      );
      expect(
        VenueTimeConverter.venueWallClockToUtc(2026, 10, 30, 0, 30),
        DateTime.utc(2026, 10, 29, 22, 30),
      );
    });

    test(
      'BookingModel.toJson serializes timestamptz columns as UTC Z and date as YYYY-MM-DD',
      () {
        final localExpires = DateTime(2026, 6, 15, 22, 30);
        final localCheckedIn = DateTime(2026, 6, 15, 20, 0);
        final model = BookingModel(
          id: 'b-1',
          userId: 'u-1',
          roomId: 'r-1',
          loungeId: 'l-1',
          date: DateTime(2026, 6, 15),
          startTime: '20:00:00',
          endTime: '22:00:00',
          durationMinutes: 120,
          totalPrice: 200,
          status: BookingStatus.pending,
          paymentStatus: PaymentStatus.unpaid,
          roomName: 'VIP 1',
          expiresAt: localExpires,
          checkedInAt: localCheckedIn,
        );

        final json = model.toJson();
        expect(json['date'], '2026-06-15');
        expect(json['expires_at'], endsWith('Z'));
        expect(json['expires_at'], localExpires.toUtc().toIso8601String());
        expect(json['checked_in_at'], endsWith('Z'));
        expect(json['checked_in_at'], localCheckedIn.toUtc().toIso8601String());
      },
    );
  });
}
