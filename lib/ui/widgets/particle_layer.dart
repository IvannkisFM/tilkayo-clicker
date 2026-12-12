import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/constants.dart';
import '../../logic/game_controller.dart';
import 'floating_text_layer.dart';

class ParticleLayer extends StatefulWidget {
  const ParticleLayer({super.key, required this.game});

  final GameController game;

  @override
  State<ParticleLayer> createState() => _ParticleLayerState();
}

class _ParticleLayerState extends State<ParticleLayer>
    with SingleTickerProviderStateMixin {
  static const _textLimit = 20;
  static const _particleLimit = 240;
  final _clock = Stopwatch()..start();
  final _random = math.Random();
  final _frames = ValueNotifier(0);
  final _particles = <_TapParticle>[];
  final _labels = <FloatingTextLayer>[];
  late final Ticker _ticker;
  late ColorScheme _colors;
  bool _motion = true;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) => _tick());
    widget.game.tapEvents.addListener(_onTap);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _colors = Theme.of(context).colorScheme;
    _motion = !MediaQuery.disableAnimationsOf(context);
    if (!_motion) _particles.clear();
  }

  @override
  void didUpdateWidget(ParticleLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.game == widget.game) return;
    oldWidget.game.tapEvents.removeListener(_onTap);
    widget.game.tapEvents.addListener(_onTap);
    _clear();
  }

  void _onTap() {
    final event = widget.game.tapEvents.value;
    if (event == null) {
      _clear();
      _frames.value++;
      return;
    }
    final now = _clock.elapsedMilliseconds;
    final position = event.position +
        Offset(_random.nextDouble() * 40 - 20, _random.nextDouble() * 24 - 12);
    final criticalColor = _colors.brightness == Brightness.dark
        ? const Color(0xffffd679)
        : const Color(0xff805600);
    if (_labels.length >= _textLimit) _labels.removeAt(0).dispose();
    _labels.add(FloatingTextLayer(event, position, now,
        event.isCritical ? criticalColor : _colors.primary));

    if (_motion) {
      final count = _random.nextInt(5) + 8;
      for (var i = 0; i < count; i++) {
        final angle = _random.nextDouble() * math.pi * 2;
        final speed = 52 + _random.nextDouble() * 100;
        _particles.add(_TapParticle(
          effect: event.effectId,
          origin: event.position,
          velocity:
              Offset(math.cos(angle) * speed, math.sin(angle) * speed - 44),
          bornAt: now,
          lifetime: 500 + _random.nextInt(401),
          radius: 2.5 + _random.nextDouble() * 5,
          angle: angle,
        ));
      }
      if (_particles.length > _particleLimit) {
        _particles.removeRange(0, _particles.length - _particleLimit);
      }
    }

    _tick();
    if (!_ticker.isActive) _ticker.start();
  }

  void _tick() {
    final now = _clock.elapsedMilliseconds;
    _particles
        .removeWhere((particle) => now - particle.bornAt >= particle.lifetime);
    while (_labels.isNotEmpty && _labels.first.expired(now)) {
      _labels.removeAt(0).dispose();
    }
    _frames.value++;
    if (_particles.isEmpty && _labels.isEmpty) _ticker.stop();
  }

  void _clear() {
    _ticker.stop();
    _particles.clear();
    for (final label in _labels) {
      label.dispose();
    }
    _labels.clear();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _TapEffectsPainter(
              frames: _frames,
              clock: _clock,
              particles: _particles,
              labels: _labels,
              motion: _motion,
            ),
          ),
        ),
      );

  @override
  void dispose() {
    widget.game.tapEvents.removeListener(_onTap);
    _clear();
    _ticker.dispose();
    _frames.dispose();
    super.dispose();
  }
}

class _TapParticle {
  const _TapParticle({
    required this.effect,
    required this.origin,
    required this.velocity,
    required this.bornAt,
    required this.lifetime,
    required this.radius,
    required this.angle,
  });

  final String effect;
  final Offset origin;
  final Offset velocity;
  final int bornAt;
  final int lifetime;
  final double radius;
  final double angle;
}

class _TapEffectsPainter extends CustomPainter {
  _TapEffectsPainter(
      {required Listenable frames,
      required this.clock,
      required this.particles,
      required this.labels,
      required this.motion})
      : super(repaint: frames);

  final Stopwatch clock;
  final List<_TapParticle> particles;
  final List<FloatingTextLayer> labels;
  final bool motion;

  @override
  void paint(Canvas canvas, Size size) {
    final now = clock.elapsedMilliseconds;
    final paint = Paint()..strokeCap = StrokeCap.round;
    if (motion) {
      for (final particle in particles) {
        final ms = now - particle.bornAt;
        if (ms >= particle.lifetime) continue;
        final t = ms / 1000;
        final opacity = 1 - ms / particle.lifetime;
        final at =
            particle.origin + particle.velocity * t + Offset(0, 100 * t * t);
        canvas.save();
        canvas.translate(at.dx, at.dy);
        _drawParticle(canvas, paint, particle, opacity);
        canvas.restore();
      }
    }
    for (final label in labels) {
      if (!label.expired(now)) label.paint(canvas, now, motion: motion);
    }
  }

  void _drawParticle(
      Canvas canvas, Paint paint, _TapParticle particle, double opacity) {
    final radius = particle.radius;
    paint.style = PaintingStyle.fill;
    switch (particle.effect) {
      case GameConstants.hearts:
        paint.color = const Color(0xffee6b9a).withValues(alpha: opacity);
        final heart = Path()..moveTo(0, radius);
        heart.cubicTo(-2 * radius, -.15 * radius, -radius, -1.6 * radius, 0,
            -.6 * radius);
        heart.cubicTo(
            radius, -1.6 * radius, 2 * radius, -.15 * radius, 0, radius);
        canvas.drawPath(heart, paint);
      case GameConstants.bubbles:
        paint.color = const Color(0xff9ad8ef).withValues(alpha: opacity * .3);
        canvas.drawCircle(Offset.zero, radius, paint);
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = const Color(0xff5aaecd).withValues(alpha: opacity * .7);
        canvas.drawCircle(Offset.zero, radius, paint);
      case GameConstants.stars:
        paint.color = const Color(0xffffc635).withValues(alpha: opacity);
        final star = Path();
        for (var i = 0; i < 10; i++) {
          final a = particle.angle + i * math.pi / 5;
          final distance = i.isEven ? radius : radius * .46;
          final point = Offset(math.cos(a), math.sin(a)) * distance;
          if (i == 0) {
            star.moveTo(point.dx, point.dy);
          } else {
            star.lineTo(point.dx, point.dy);
          }
        }
        canvas.drawPath(star..close(), paint);
      default:
        final alongRay =
            Offset(math.cos(particle.angle), math.sin(particle.angle));
        paint
          ..color = const Color(0xffe6ac36).withValues(alpha: opacity)
          ..strokeWidth = 2.2;
        canvas.drawLine(Offset.zero, alongRay * (radius + 3), paint);
    }
  }

  @override
  bool shouldRepaint(_TapEffectsPainter oldDelegate) =>
      motion != oldDelegate.motion;
}
