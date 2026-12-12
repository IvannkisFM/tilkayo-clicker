import 'dart:collection';

import '../core/constants.dart';

class TapRateGuard {
  final _recent = Queue<DateTime>();
  DateTime? _deadline;

  bool get isBlocked => _deadline != null;

  bool acceptTap(DateTime now) {
    if (isBlocked) return false;
    if (_recent.isNotEmpty && now.isBefore(_recent.last)) _recent.clear();
    final cutoff = now.subtract(
        const Duration(milliseconds: GameConstants.autoclickerWindowMs));
    while (_recent.isNotEmpty && _recent.first.isBefore(cutoff)) {
      _recent.removeFirst();
    }
    _recent.addLast(now);
    if (_recent.length <= GameConstants.maxCps) return true;

    _deadline =
        now.add(const Duration(seconds: GameConstants.autoclickerBlockSeconds));
    return false;
  }

  int secondsLeft(DateTime now) {
    final deadline = _deadline;
    if (deadline == null || !deadline.isAfter(now)) return 0;
    return (deadline.difference(now).inMicroseconds /
            Duration.microsecondsPerSecond)
        .ceil()
        .clamp(1, GameConstants.autoclickerBlockSeconds);
  }

  bool release(DateTime now) {
    if (!isBlocked || secondsLeft(now) > 0) return false;
    reset();
    return true;
  }

  void reset() {
    _recent.clear();
    _deadline = null;
  }
}
