import '../entities/booking.dart';

enum SessionTimerKind { remaining, overtime, elapsed, unavailable }

/// Read-only presentation of the canonical schedule. Never transitions a booking.
class SessionTimerReading {
  const SessionTimerReading(this.kind, this.duration);
  final SessionTimerKind kind;
  final Duration duration;

  static SessionTimerReading at(Booking booking, DateTime deviceNow) {
    if (!booking.hasSessionTiming) {
      return const SessionTimerReading(
        SessionTimerKind.unavailable,
        Duration.zero,
      );
    }
    final now = deviceNow.toUtc().add(booking.serverClockOffset);
    if (booking.isOpenEnded) {
      final start = booking.openTimeStartedAt?.toUtc();
      if (start == null) {
        return const SessionTimerReading(
          SessionTimerKind.unavailable,
          Duration.zero,
        );
      }
      final end = booking.openTimeEndedAt?.toUtc() ?? now;
      if (end.isBefore(start)) {
        return const SessionTimerReading(
          SessionTimerKind.elapsed,
          Duration.zero,
        );
      }
      return SessionTimerReading(
        SessionTimerKind.elapsed,
        end.difference(start),
      );
    }
    final end = booking.endDateTime?.toUtc();
    if (end == null || booking.startDateTime == null) {
      return const SessionTimerReading(
        SessionTimerKind.unavailable,
        Duration.zero,
      );
    }
    final remaining = end.difference(now);
    return SessionTimerReading(
      remaining.isNegative
          ? SessionTimerKind.overtime
          : SessionTimerKind.remaining,
      remaining.isNegative ? -remaining : remaining,
    );
  }

  String get text {
    if (kind == SessionTimerKind.unavailable) return '—';
    final seconds = duration.inSeconds;
    final h = (seconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((seconds ~/ 60) % 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return seconds >= 3600 ? '$h:$m:$s' : '$m:$s';
  }
}
