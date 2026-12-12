import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/strings.dart';
import '../../data/models/buff_def.dart';
import '../../logic/game_controller.dart';
import 'purchase_button.dart';

class BuffCard extends StatelessWidget {
  const BuffCard({super.key, required this.buff});

  final BuffDef buff;

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameController>();
    final status = context.select((GameController game) => (
          remaining: game.buffSecondsLeft(buff.id),
          canBuy: game.canBuyBuff(buff.id),
          hasAutoRate: game.autoRate > 0,
          duration: game.buffDuration(buff),
        ));
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isActive = status.remaining > 0;
    return Card.filled(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              CircleAvatar(
                  backgroundColor: colors.tertiaryContainer,
                  foregroundColor: colors.onTertiaryContainer,
                  child: Icon(buff.icon)),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(buff.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(buff.description, style: theme.textTheme.bodyMedium),
                  ])),
            ]),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                      AppStrings.topazAmount('${buff.price}',
                          count: buff.price),
                      style: theme.textTheme.titleSmall),
                  Text(
                    isActive
                        ? AppStrings.buffTimeLeft(
                            formatDuration(status.remaining))
                        : buff.isInstant
                            ? AppStrings.instant
                            : formatDuration(status.duration.inSeconds),
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: isActive
                            ? colors.primary
                            : colors.onSurfaceVariant),
                  ),
                ]),
                PurchaseButton(
                  onPurchase:
                      status.canBuy ? () => game.buyBuff(buff.id) : null,
                  label: Text(isActive
                      ? AppStrings.buffExtend
                      : AppStrings.buffActivate),
                ),
              ],
            ),
            if (buff.isInstant && !status.hasAutoRate)
              Text(AppStrings.noAutopaw,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
