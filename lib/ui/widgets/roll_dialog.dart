import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/strings.dart';
import '../../logic/game_controller.dart';
import '../../logic/skins_catalog.dart';

typedef RollResult = ({String skinId, bool duplicate, int refund});

class RollDialog extends StatefulWidget {
  const RollDialog({super.key, required this.rarity, required this.result});

  final String rarity;
  final RollResult result;

  @override
  State<RollDialog> createState() => _RollDialogState();
}

class _RollDialogState extends State<RollDialog>
    with SingleTickerProviderStateMixin {
  static const _cardWidth = 104.0;
  static const _gap = 10.0;
  static const _step = _cardWidth + _gap;
  static const _winIndex = 28;
  static const _itemCount = 34;

  final _scroll = ScrollController();
  final _random = math.Random();
  late RollResult _result;
  late List<String> _strip;
  late final AnimationController _ticker;
  bool _revealed = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _result = widget.result;
    _strip = _buildStrip();
    _ticker = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 4200));
    _ticker.addListener(_onTick);
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  List<String> _buildStrip() {
    final pool = skinsCatalog.values
        .where((skin) => skin.rarity == widget.rarity && skin.rollable)
        .map((skin) => skin.id)
        .toList();
    return List.generate(_itemCount, (index) {
      if (index == _winIndex) return _result.skinId;
      return pool[_random.nextInt(pool.length)];
    });
  }

  bool get _motion => !MediaQuery.disableAnimationsOf(context);

  void _start() {
    if (!mounted || _started) return;
    if (!_scroll.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _start());
      return;
    }
    _started = true;
    _revealed = false;
    final viewport = _scroll.position.viewportDimension;
    final jitter = (_random.nextDouble() - .5) * _cardWidth * .6;
    final target = _winIndex * _step + _cardWidth / 2 - viewport / 2 + jitter;
    if (!_motion) {
      _scroll.jumpTo(target.clamp(0.0, _scroll.position.maxScrollExtent));
      setState(() => _revealed = true);
      return;
    }
    _animStart = _scroll.offset;
    _animEnd = target.clamp(0.0, _scroll.position.maxScrollExtent);
    _ticker.forward(from: 0).whenComplete(() {
      if (mounted) setState(() => _revealed = true);
    });
  }

  double _animStart = 0;
  double _animEnd = 0;

  void _onTick() {
    if (!_scroll.hasClients) return;
    final t = Curves.easeOutQuart.transform(_ticker.value);
    _scroll.jumpTo(_animStart + (_animEnd - _animStart) * t);
  }

  void _close() => Navigator.of(context).pop();

  void _reroll() {
    final game = context.read<GameController>();
    final next = game.rollSkin(widget.rarity);
    if (next.skinId.isEmpty) return;
    setState(() {
      _result = next;
      _strip = _buildStrip();
      _revealed = false;
      _started = false;
    });
    _scroll.jumpTo(0);
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameController>();
    final theme = Theme.of(context);
    final skin = skinsCatalog[_result.skinId]!;
    final color = skin.color;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _revealed ? skin.name : AppStrings.rollButton,
              style: theme.textTheme.titleLarge?.copyWith(
                color: _revealed ? color : null,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 140,
              child: Stack(
                children: [
                  ClipRect(
                    child: ListView.builder(
                      controller: _scroll,
                      scrollDirection: Axis.horizontal,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _strip.length,
                      itemBuilder: (context, index) =>
                          _RollCard(skinId: _strip[index], index: index),
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Center(
                        child: Container(
                          width: 2,
                          color: color.withValues(alpha: .9),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Center(
                      child:
                          Icon(Icons.arrow_drop_down, size: 34, color: color),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (_revealed) ...[
              Row(
                children: [
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: Image.asset(skin.asset,
                        fit: BoxFit.contain, cacheWidth: 200),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.rollResult(skin.name),
                          style: theme.textTheme.titleMedium
                              ?.copyWith(color: color),
                        ),
                        if (_result.duplicate)
                          Text(
                            AppStrings.rollRefund(_result.refund),
                            style: theme.textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _close,
                  child: const Text(AppStrings.close),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed:
                      game.canRoll(widget.rarity) && _revealed ? _reroll : null,
                  child: const Text(AppStrings.rollAgain),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ticker.removeListener(_onTick);
    _ticker.dispose();
    _scroll.dispose();
    super.dispose();
  }
}

class _RollCard extends StatelessWidget {
  const _RollCard({required this.skinId, required this.index});

  final String skinId;
  final int index;

  @override
  Widget build(BuildContext context) {
    final skin = skinsCatalog[skinId]!;
    final color = skin.color;
    return Container(
      width: _RollDialogState._cardWidth,
      margin: const EdgeInsets.only(right: _RollDialogState._gap),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: .55)),
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
      ),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(4),
              child:
                  Image.asset(skin.asset, fit: BoxFit.contain, cacheWidth: 180),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
            child: Text(
              skin.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style:
                  Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
