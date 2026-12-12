import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/strings.dart';
import '../../logic/game_controller.dart';

class OfflineDialog extends StatelessWidget {
  const OfflineDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final reward = context.select((GameController game) => game.pendingOffline);
    if (reward == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return PopScope(
      canPop: false,
      child: AlertDialog(
        scrollable: true,
        icon:
            const CircleAvatar(radius: 24, child: Icon(Icons.nightlight_round)),
        title: const Text(AppStrings.offlineTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppStrings.offlineBody(formatAwayTime(reward.duration)),
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              AppStrings.offlineEarned(formatCoins(reward.coins)),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(color: theme.colorScheme.primary),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () {
              context.read<GameController>().collectOffline();
              Navigator.of(context).pop();
            },
            child: const Text(AppStrings.offlineCollect),
          )
        ],
      ),
    );
  }
}
