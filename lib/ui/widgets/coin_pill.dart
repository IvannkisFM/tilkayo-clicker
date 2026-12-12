import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../core/strings.dart';
import '../../logic/game_controller.dart';

class CoinPill extends StatelessWidget {
  const CoinPill({super.key, required this.topazes});

  final bool topazes;

  @override
  Widget build(BuildContext context) {
    if (topazes) {
      final amount = context.select((GameController game) => game.topazes);
      return _Pill(
        icon: Icons.diamond_outlined,
        text: groupDigits(amount),
        semanticLabel:
            AppStrings.topazAmount(groupDigits(amount), count: amount),
      );
    }
    final balance =
        context.select((GameController game) => game.coins.floorToDouble());
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: balance, end: balance),
      duration:
          disableAnimations ? Duration.zero : const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      builder: (context, value, _) => _Pill(
        icon: Icons.toll_rounded,
        text: formatCoins(value),
        semanticLabel:
            AppStrings.coinAmount(formatCoins(balance), count: balance.toInt()),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(
      {required this.icon, required this.text, required this.semanticLabel});

  final IconData icon;
  final String text;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: ShapeDecoration(
            color: theme.colorScheme.surfaceContainerHigh,
            shape: const StadiumBorder()),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: 7),
            Flexible(
              child: Text(text,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontFamily: GameConstants.fontFamily,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  )),
            ),
          ],
        ),
      ),
    );
  }
}
