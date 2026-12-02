import '../../domain/services/session_timer_reading.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../domain/entities/booking.dart';
import 'session_fact.dart';
import 'session_ticker.dart';

class SessionLiveClock extends StatelessWidget {
  final Booking booking;
  const SessionLiveClock({super.key, required this.booking});
  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final now = SessionTickerScope.nowOf(context);
    final start = booking.startDateTime;
    if (booking.status != BookingStatus.inProgress) {
      final waiting = booking.status == BookingStatus.upcoming;
      if (!waiting ||
          start == null ||
          !now.add(booking.serverClockOffset).isBefore(start)) {
        return SessionFact(
          label: 'cashier.sessionState'.tr(),
          value: waiting
              ? 'cashier.awaitingStart'.tr()
              : booking.status.toDbString().tr(),
        );
      }
    }
    if (booking.status == BookingStatus.upcoming &&
        start != null &&
        now.add(booking.serverClockOffset).isBefore(start)) {
      return SessionFact(
        label: 'starts_in'.tr(),
        value: SessionTimerReading(
          SessionTimerKind.remaining,
          start.difference(now.add(booking.serverClockOffset)),
        ).text,
      );
    }
    final reading = SessionTimerReading.at(booking, now);
    return SessionFact(
      label: switch (reading.kind) {
        SessionTimerKind.elapsed => 'cashier.elapsed'.tr(),
        SessionTimerKind.overtime => 'cashier.overtime'.tr(),
        SessionTimerKind.remaining => 'cashier.remaining'.tr(),
        SessionTimerKind.unavailable => 'cashier.unavailable'.tr(),
      },
      value: reading.text,
    );
  }
}
