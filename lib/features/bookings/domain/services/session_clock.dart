/// A monotonic display clock. Server response offsets calibrate this timeline.
/// Wall-clock corrections during a running app cannot jump session timers.
class SessionClock {
  SessionClock({DateTime? anchor}) : _anchor = anchor ?? DateTime.now();
  static final shared = SessionClock();
  final DateTime _anchor;
  final Stopwatch _elapsed = Stopwatch()..start();
  DateTime now() => _anchor.add(_elapsed.elapsed);
}
