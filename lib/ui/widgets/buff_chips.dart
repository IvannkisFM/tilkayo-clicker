import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/strings.dart';
import '../../logic/buffs_catalog.dart';
import '../../logic/game_controller.dart';

class BuffChips extends StatelessWidget {
  const BuffChips({super.key});

  @override
  Widget build(BuildContext context) {
    final timers = context.select((GameController game) => <String, int>{
          for (final id in buffsCatalog.keys)
            if (game.buffSecondsLeft(id) case final seconds when seconds > 0)
              id: seconds,
        });
    if (timers.isEmpty) return const SizedBox.shrink();

    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final entry in timers.entries)
            Chip(
              avatar: Icon(buffsCatalog[entry.key]!.icon,
                  size: 17, color: colors.onTertiaryContainer),
              backgroundColor: colors.tertiaryContainer,
              side: BorderSide.none,
              labelStyle: TextStyle(color: colors.onTertiaryContainer),
              label: Text(AppStrings.buffChip(
                  buffsCatalog[entry.key]!.name, formatDuration(entry.value))),
            ),
        ],
      ),
    );
  }
}
