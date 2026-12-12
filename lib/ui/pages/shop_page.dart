import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../core/strings.dart';
import '../../logic/buffs_catalog.dart';
import '../../logic/effects_catalog.dart';
import '../../logic/game_controller.dart';
import '../widgets/buff_card.dart';
import '../widgets/effect_card.dart';

class ShopPage extends StatelessWidget {
  const ShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    final heading = Theme.of(context).textTheme.headlineSmall;
    final effects = effectsCatalog.values.toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(AppStrings.exchangeSection, style: heading),
        const SizedBox(height: 12),
        const _ExchangeCard(),
        const SizedBox(height: 24),
        Text(AppStrings.buffsTitle, style: heading),
        const SizedBox(height: 12),
        for (final buff in buffsCatalog.values) ...[
          BuffCard(buff: buff),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 12),
        Text(AppStrings.effectsTitle, style: heading),
        const SizedBox(height: 12),
        for (var index = 0; index < effects.length; index += 2) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: EffectCard(effect: effects[index])),
                const SizedBox(width: 12),
                Expanded(child: EffectCard(effect: effects[index + 1])),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _ExchangeCard extends StatelessWidget {
  const _ExchangeCard();

  @override
  Widget build(BuildContext context) {
    final status = context.select((GameController game) =>
        (game.coins.floorToDouble(), game.maxExchangeTopazes));
    final theme = Theme.of(context);
    final balance =
        AppStrings.coinAmount(formatCoins(status.$1), count: status.$1.toInt());

    void exchange(int count) {
      final amount = context.read<GameController>().exchangeTopaz(count);
      if (amount == 0) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(AppStrings.exchanged(amount))));
    }

    return Card.filled(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.exchangeTitle,
                style: theme.textTheme.titleLarge
                    ?.copyWith(color: theme.colorScheme.onPrimaryContainer)),
            const SizedBox(height: 4),
            Text(AppStrings.exchangeRate,
                style: TextStyle(color: theme.colorScheme.onPrimaryContainer)),
            Text(AppStrings.exchangeBalance(balance),
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onPrimaryContainer)),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final count in [
                GameConstants.exchangeSingle,
                GameConstants.exchangeBulk
              ])
                FilledButton.tonal(
                  onPressed: status.$2 >= count ? () => exchange(count) : null,
                  child: Text(AppStrings.gain('$count')),
                ),
              FilledButton(
                onPressed: status.$2 > 0
                    ? () => exchange(GameConstants.exchangeMax)
                    : null,
                child: const Text(AppStrings.max),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
