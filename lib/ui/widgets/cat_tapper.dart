import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/strings.dart';
import '../../logic/game_controller.dart';
import 'particle_layer.dart';

class CatTapper extends StatefulWidget {
  const CatTapper({super.key, required this.size});

  final double size;

  @override
  State<CatTapper> createState() => _CatTapperState();
}

class _CatTapperState extends State<CatTapper> with TickerProviderStateMixin {
  late final GameController _game = context.read<GameController>();
  late final AnimationController _breath;
  late final AnimationController _squash;
  late final AnimationController _shake;
  Animatable<double> _pressMotion = ConstantTween(0);
  bool _motion = true;

  @override
  void initState() {
    super.initState();
    _breath =
        AnimationController(vsync: this, duration: const Duration(seconds: 3));
    _squash = AnimationController(vsync: this);
    _shake = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 220), value: 1);
    _game.tapEvents.addListener(_onTapEvent);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion = !MediaQuery.disableAnimationsOf(context);
    if (_motion && !_breath.isAnimating) {
      _breath.repeat(reverse: true);
    } else if (!_motion) {
      _breath.reset();
      _shake.value = 1;
      _squash.stop();
      _pressMotion = ConstantTween(0);
    }
  }

  void _onTapEvent() {
    final event = _game.tapEvents.value;
    if (event == null) {
      _shake.value = 1;
    } else if (_motion && event.isCritical) {
      _shake.forward(from: 0);
    }
  }

  void _press() {
    if (!_motion || _game.isAutoclickerBlocked) return;
    _pressMotion = Tween(begin: _pressMotion.evaluate(_squash), end: 1.0)
        .chain(CurveTween(curve: Curves.easeOut));
    _squash.duration = const Duration(milliseconds: 80);
    _squash.forward(from: 0);
  }

  void _release({bool completeTap = false}) {
    if (!_motion) return;
    final pressure = _pressMotion.evaluate(_squash);
    final finishPress = completeTap && pressure < .95;
    const shortPressMs = 30;
    const releaseMs = 260;
    _pressMotion = TweenSequence<double>([
      if (finishPress)
        TweenSequenceItem(
          tween: Tween(begin: pressure, end: 1.0)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: shortPressMs.toDouble(),
        ),
      TweenSequenceItem(
        tween: Tween(begin: finishPress ? 1.0 : pressure, end: 0.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: releaseMs.toDouble(),
      ),
    ]);
    _squash.duration =
        Duration(milliseconds: releaseMs + (finishPress ? shortPressMs : 0));
    _squash.forward(from: 0);
  }

  void _tap(Offset position) {
    _game.tap(position);
    _release(completeTap: !_game.isAutoclickerBlocked);
  }

  @override
  Widget build(BuildContext context) {
    final name = context.select((GameController game) => game.catName);
    final skinId = context.select((GameController game) => game.selectedSkin);
    final asset = GameConstants.skins[skinId]?.$1 ?? GameConstants.catAsset;
    final glow = Theme.of(context).colorScheme.primaryContainer;
    return SizedBox.square(
      dimension: widget.size,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
                gradient: RadialGradient(
              center: const Alignment(0, .22),
              radius: .54,
              colors: [glow.withValues(alpha: .35), glow.withValues(alpha: 0)],
              stops: const [.32, 1],
            )),
          ),
          Semantics(
            label: AppStrings.petCat(name),
            button: true,
            onTap: () => _tap(Offset(widget.size / 2, widget.size / 2)),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapDown: (_) => _press(),
              onTapUp: (details) => _tap(details.localPosition),
              onTapCancel: _release,
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: Listenable.merge([_breath, _squash, _shake]),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Image(
                        image: AssetImage(asset),
                        fit: BoxFit.contain,
                        excludeFromSemantics: true),
                  ),
                  builder: (context, sprite) {
                    final breath =
                        1 + .02 * Curves.easeInOut.transform(_breath.value);
                    final pressure = _pressMotion.evaluate(_squash);
                    final phase = _shake.value;
                    final shake =
                        math.sin(phase * math.pi * 4) * (1 - phase) * 5;
                    return Transform.translate(
                      offset: Offset(shake, 0),
                      child: Transform.scale(
                        scaleX: breath * (1 - .10 * pressure),
                        scaleY: breath * (1 - .08 * pressure),
                        alignment: Alignment.bottomCenter,
                        child: sprite,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          ParticleLayer(game: _game),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _game.tapEvents.removeListener(_onTapEvent);
    _breath.dispose();
    _squash.dispose();
    _shake.dispose();
    super.dispose();
  }
}
