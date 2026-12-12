import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../core/strings.dart';
import '../../logic/game_controller.dart';

class FloatingTextLayer {
  FloatingTextLayer(TapEvent event, this.origin, this.bornAt, this.color)
      : _label = TextPainter(
          text: TextSpan(
            text: [
              if (event.isCritical) AppStrings.crit,
              AppStrings.gain(formatCoins(event.gain))
            ].join('\n'),
            style: TextStyle(
              fontFamily: GameConstants.fontFamily,
              fontWeight: FontWeight.w700,
              fontSize: event.isCritical ? 24 : 20,
              color: color,
              height: 1.05,
            ),
          ),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
        )..layout();

  static const lifetimeMs = 600;
  final Offset origin;
  final int bornAt;
  final Color color;
  final TextPainter _label;

  bool expired(int at) => at - bornAt >= lifetimeMs;

  void paint(Canvas canvas, int now, {required bool motion}) {
    final age = (now - bornAt) / lifetimeMs;
    final rise = motion ? 60 * Curves.easeOut.transform(age.clamp(0, 1)) : 18.0;
    final topLeft = origin - Offset(_label.width / 2, _label.height + rise);
    if (motion) {
      final alpha = (1 - age).clamp(0.0, 1.0);
      canvas.saveLayer(topLeft & _label.size,
          Paint()..color = color.withValues(alpha: alpha));
    }
    _label.paint(canvas, topLeft);
    if (motion) canvas.restore();
  }

  void dispose() => _label.dispose();
}
