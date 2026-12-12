import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../core/strings.dart';
import '../../data/models/upgrade_def.dart';
import '../../logic/game_controller.dart';
import 'purchase_button.dart';

class UpgradeCard extends StatelessWidget {
  const UpgradeCard({super.key, required this.upgrade});

  final UpgradeDef upgrade;

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameController>();
    final status = context.select((GameController game) => (
          locked: game.playerLevel < upgrade.unlockLevel,
          level: game.upgradeLevel(upgrade.id),
          canBuy: game.canBuyUpgrade(upgrade.id),
          needsTaps: upgrade.id == GameConstants.tapPower &&
              game.totalTaps < GameConstants.firstUpgradeTaps,
        ));
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final maxed = status.level >= upgrade.maxLevel;
    final current = game.upgradeEffect(upgrade.id, status.level);
    final details = status.locked
        ? AppStrings.unlockAtLevel(upgrade.unlockLevel)
        : maxed
            ? '${AppStrings.levelShort(status.level)} · $current'
            : AppStrings.upgradePreview(status.level, current,
                game.upgradeEffect(upgrade.id, status.level + 1));

    final leading = CircleAvatar(
      radius: 22,
      backgroundColor: colors.primaryContainer,
      foregroundColor: colors.onPrimaryContainer,
      child: Icon(status.locked ? Icons.lock_outline : upgrade.icon),
    );
    final information = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(upgrade.name, style: theme.textTheme.titleMedium),
        const SizedBox(height: 2),
        Text(details,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: colors.onSurfaceVariant)),
        if (status.needsTaps) ...[
          const SizedBox(height: 4),
          Text(AppStrings.firstUpgradeHint,
              style:
                  theme.textTheme.bodySmall?.copyWith(color: colors.primary)),
        ],
      ],
    );

    final Widget? action;
    if (status.locked) {
      action = null;
    } else if (maxed) {
      action = Chip(
          label: const Text(AppStrings.max),
          backgroundColor: colors.secondaryContainer,
          side: BorderSide.none);
    } else {
      final cost = upgrade.cost(status.level);
      final formatted = formatCoins(cost.toDouble());
      action = PurchaseButton(
        onPurchase: status.canBuy ? () => game.buyUpgrade(upgrade.id) : null,
        label: Semantics(
          label: AppStrings.coinAmount(formatted, count: cost),
          excludeSemantics: true,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.toll_rounded, size: 16),
            const SizedBox(width: 5),
            Text(formatted),
          ]),
        ),
      );
    }

    return Opacity(
      opacity: status.locked ? .45 : 1,
      child: Card.filled(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: LayoutBuilder(builder: (context, box) {
            final stacked = action != null &&
                (box.maxWidth < 275 ||
                    MediaQuery.textScalerOf(context).scale(16) > 22);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(children: [
                  leading,
                  const SizedBox(width: 12),
                  Expanded(child: information),
                  if (action != null && !stacked) ...[
                    const SizedBox(width: 8),
                    action
                  ],
                ]),
                if (stacked) ...[const SizedBox(height: 8), action],
              ],
            );
          }),
        ),
      ),
    );
  }
}
