import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/strings.dart';
import '../../logic/game_controller.dart';
import '../../logic/skins_catalog.dart';
import '../widgets/roll_dialog.dart';

class SkinsPage extends StatelessWidget {
  const SkinsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameController>();
    final heading = Theme.of(context).textTheme.headlineSmall;
    final ownedCount = game.ownedSkins.length;
    final totalCount = skinsCatalog.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          children: [
            Expanded(child: Text(AppStrings.skinsTitle, style: heading)),
            Text('$ownedCount / $totalCount',
                style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 12),
        const _ChristmasCard(),
        const SizedBox(height: 20),
        Text(AppStrings.rollSection, style: heading),
        const SizedBox(height: 12),
        const _RollGrid(),
        const SizedBox(height: 20),
        Text(AppStrings.skinsCollection, style: heading),
        const SizedBox(height: 12),
        const _SkinGrid(),
      ],
    );
  }
}

class _ChristmasCard extends StatelessWidget {
  const _ChristmasCard();

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameController>();
    final owned = game.ownsSkin(GameConstants.christmasSkinId);
    final available = game.isChristmasAvailable;
    if (owned || !available) {
      if (owned) return const SizedBox.shrink();
      return Card.filled(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        child: ListTile(
          leading: const Icon(Icons.lock_outline),
          title: Text(AppStrings.skinNames[GameConstants.christmasSkinId]!),
          subtitle: const Text(AppStrings.christmasGone),
        ),
      );
    }
    final skin = skinsCatalog[GameConstants.christmasSkinId]!;
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: SkinRarity.eventGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          SizedBox(
            width: 84,
            height: 84,
            child:
                Image.asset(skin.asset, fit: BoxFit.contain, cacheWidth: 240),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(skin.name, style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(AppStrings.christmasUntil,
                    style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xffb23a3a),
            ),
            onPressed: () {
              precacheImage(AssetImage(skin.asset), context);
              game.claimChristmasSkin();
            },
            child: const Text(AppStrings.christmasClaim),
          ),
        ],
      ),
    );
  }
}

class _RollGrid extends StatelessWidget {
  const _RollGrid();

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameController>();
    final rarities = [
      GameConstants.skinCommon,
      GameConstants.skinUncommon,
      GameConstants.skinEpic,
      GameConstants.skinLegendary,
    ];
    return Column(
      children: [
        for (final rarity in rarities) ...[
          _RollCard(rarity: rarity, game: game),
          if (rarity != rarities.last) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _RollCard extends StatelessWidget {
  const _RollCard({required this.rarity, required this.game});

  final String rarity;
  final GameController game;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = SkinRarity.color(rarity);
    final price = GameConstants.rollPrices[rarity]!;
    final all = skinsCatalog.values.where((s) => s.rarity == rarity).toList();
    final owned = all.where((s) => game.ownsSkin(s.id)).length;
    final enabled = game.canRoll(rarity);
    return Card.filled(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: color.withValues(alpha: .55), width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(SkinRarity.name(rarity),
                      style:
                          theme.textTheme.titleSmall?.copyWith(color: color)),
                  Text(
                    '$owned / ${all.length} · '
                    '${AppStrings.topazAmount('$price', count: price)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            FilledButton.tonal(
              onPressed: enabled ? () => _roll(context, rarity) : null,
              child: const Text(AppStrings.rollButton),
            ),
          ],
        ),
      ),
    );
  }

  void _roll(BuildContext context, String rarity) {
    final result = game.rollSkin(rarity);
    if (result.skinId.isEmpty) return;
    showDialog<void>(
      context: context,
      builder: (_) => RollDialog(rarity: rarity, result: result),
    );
  }
}

class _SkinGrid extends StatelessWidget {
  const _SkinGrid();

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameController>();
    final ids = skinsCatalog.keys.toList();
    return GridView.count(
      crossAxisCount: 3,
      childAspectRatio: .74,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final id in ids) _SkinTile(skin: skinsCatalog[id]!, game: game),
      ],
    );
  }
}

class _SkinTile extends StatelessWidget {
  const _SkinTile({required this.skin, required this.game});

  final SkinDef skin;
  final GameController game;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final owned = game.ownsSkin(skin.id);
    final selected = game.selectedSkin == skin.id;
    final color = skin.color;
    return Semantics(
      button: owned,
      selected: selected,
      label: skin.name,
      child: Card.filled(
        clipBehavior: Clip.antiAlias,
        color: selected
            ? Color.alphaBlend(
                color.withValues(alpha: .18), colors.surfaceContainerHigh)
            : colors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected
                ? color
                : owned
                    ? color.withValues(alpha: .45)
                    : colors.outlineVariant,
            width: selected ? 2.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: owned
              ? () {
                  precacheImage(AssetImage(skin.asset), context);
                  game.selectSkin(skin.id);
                }
              : null,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Opacity(
                        opacity: owned ? 1 : .35,
                        child: ColorFiltered(
                          colorFilter: owned
                              ? const ColorFilter.mode(
                                  Colors.transparent, BlendMode.dst)
                              : const ColorFilter.matrix(<double>[
                                  0.2126, 0.7152, 0.0722, 0, 0, //
                                  0.2126, 0.7152, 0.0722, 0, 0, //
                                  0.2126, 0.7152, 0.0722, 0, 0, //
                                  0, 0, 0, 1, 0,
                                ]),
                          child: Image.asset(skin.asset,
                              fit: BoxFit.contain, cacheWidth: 220),
                        ),
                      ),
                      if (!owned)
                        const Center(child: Icon(Icons.lock_outline, size: 22)),
                      if (selected)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Icon(Icons.check_circle_rounded,
                              size: 18, color: color),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  skin.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
