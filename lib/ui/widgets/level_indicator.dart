import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../core/strings.dart';
import '../../logic/game_controller.dart';

class LevelIndicator extends StatelessWidget {
  const LevelIndicator({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final progress = context.select((GameController game) {
      final level = game.playerLevel;
      final maxed = level == GameConstants.maxLevel;
      return (
        level: level,
        ratio: game.levelProgress,
        next: game.xpForNextLevel,
        taps: maxed ? 0 : game.totalTaps
      );
    });
    final theme = Theme.of(context);
    final details = progress.level == GameConstants.maxLevel
        ? AppStrings.levelMax
        : AppStrings.levelProgress(
            groupDigits(progress.taps), groupDigits(progress.next));
    final label = compact
        ? AppStrings.levelShort(progress.level)
        : AppStrings.levelLong(progress.level);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(label, style: theme.textTheme.titleSmall),
            const SizedBox(width: 8),
            Expanded(
                child: Text(details,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ))),
          ],
        ),
        const SizedBox(height: 7),
        LinearProgressIndicator(
          value: progress.ratio,
          minHeight: 4,
          borderRadius: BorderRadius.circular(4),
          semanticsLabel: label,
        ),
      ],
    );
  }
}
