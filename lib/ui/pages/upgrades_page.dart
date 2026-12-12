import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/strings.dart';
import '../../logic/game_controller.dart';
import '../../logic/upgrades_catalog.dart';
import '../widgets/level_indicator.dart';
import '../widgets/upgrade_card.dart';

class UpgradesPage extends StatefulWidget {
  const UpgradesPage({super.key});

  @override
  State<UpgradesPage> createState() => UpgradesPageState();
}

class UpgradesPageState extends State<UpgradesPage> {
  final _cardKeys = {for (final id in upgradesCatalog.keys) id: GlobalKey()};

  void reveal(String id) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final card = _cardKeys[id]?.currentContext;
      if (!mounted || card == null) return;
      Scrollable.ensureVisible(
        card,
        alignment: .15,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // All ten keys stay available for a level-up SnackBar scroll target.
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(AppStrings.tabUpgrades,
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              const LevelIndicator(),
              const SizedBox(height: 8),
              const _Income(),
              const SizedBox(height: 16),
              for (final upgrade in upgradesCatalog.values) ...[
                UpgradeCard(key: _cardKeys[upgrade.id], upgrade: upgrade),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ],
      );
}

class _Income extends StatelessWidget {
  const _Income();

  @override
  Widget build(BuildContext context) => Text(AppStrings.incomeLabel(
        formatRate(context.select((GameController game) => game.autoRate)),
      ));
}
