import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/strings.dart';
import '../../logic/game_controller.dart';
import '../widgets/buff_chips.dart';
import '../widgets/cat_tapper.dart';
import '../widgets/level_indicator.dart';

class GamePage extends StatelessWidget {
  const GamePage({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final size = math.min(
              320.0,
              math.min(
                  box.maxWidth - 32, math.max(144.0, box.maxHeight - 158)));
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LevelIndicator(compact: true),
                          BuffChips(),
                        ]),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Column(children: [
                        const _CatName(),
                        const SizedBox(height: 4),
                        CatTapper(size: size),
                        const SizedBox(height: 8),
                        Text(AppStrings.tapHint,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                )),
                      ]),
                    ),
                    const _PassiveIncome(),
                  ],
                ),
              ),
            ),
          );
        },
      );
}

class _CatName extends StatelessWidget {
  const _CatName();

  @override
  Widget build(BuildContext context) => Text(
        context.select((GameController game) => game.catName),
        style: Theme.of(context).textTheme.headlineMedium,
        textAlign: TextAlign.center,
      );
}

class _PassiveIncome extends StatelessWidget {
  const _PassiveIncome();

  @override
  Widget build(BuildContext context) {
    final rate = context.select((GameController game) => game.autoRate);
    return rate <= 0
        ? const SizedBox.shrink()
        : Text(
            AppStrings.coinsPerSec(formatRate(rate)),
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(color: Theme.of(context).colorScheme.primary),
            textAlign: TextAlign.center,
          );
  }
}
