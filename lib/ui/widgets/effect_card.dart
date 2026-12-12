import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/strings.dart';
import '../../data/models/tap_effect_def.dart';
import '../../logic/game_controller.dart';

class EffectCard extends StatelessWidget {
  const EffectCard({super.key, required this.effect});

  final TapEffectDef effect;

  @override
  Widget build(BuildContext context) {
    final status = context.select((GameController game) => (
          owned: game.ownsEffect(effect.id),
          selected: game.selectedEffect == effect.id,
          enabled: game.canBuyOrSelectEffect(effect.id),
        ));
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final label = status.selected
        ? AppStrings.effectSelected
        : status.owned
            ? AppStrings.effectSelect
            : AppStrings.effectBuy;
    final price = effect.inTopazes
        ? AppStrings.topazAmount('${effect.price}', count: effect.price)
        : AppStrings.coinAmount(groupDigits(effect.price), count: effect.price);
    return Card.filled(
      color: status.selected
          ? colors.secondaryContainer
          : colors.surfaceContainerHigh,
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        selected: status.selected,
        enabled: status.enabled || status.selected,
        child: InkWell(
          onTap: status.enabled
              ? () =>
                  context.read<GameController>().buyOrSelectEffect(effect.id)
              : null,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(effect.icon, size: 23, color: colors.tertiary),
                const SizedBox(height: 6),
                Text(effect.name, style: theme.textTheme.titleMedium),
                const SizedBox(height: 3),
                Text(status.owned ? label : price,
                    style: theme.textTheme.bodySmall),
                const SizedBox(height: 4),
                if (status.selected)
                  Icon(Icons.check_circle_rounded,
                      size: 20, color: colors.primary)
                else if (!status.owned)
                  Text(label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: status.enabled
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
