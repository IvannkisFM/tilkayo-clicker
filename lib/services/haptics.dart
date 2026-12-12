import 'dart:async';

import 'package:flutter/services.dart';

abstract final class GameHaptics {
  static void tap({required bool enabled, required bool critical}) {
    if (!enabled) return;
    unawaited(critical
        ? HapticFeedback.mediumImpact()
        : HapticFeedback.lightImpact());
  }

  static void selection(bool enabled) {
    if (enabled) unawaited(HapticFeedback.selectionClick());
  }

  static void blocked(bool enabled) {
    if (enabled) unawaited(HapticFeedback.heavyImpact());
  }
}
