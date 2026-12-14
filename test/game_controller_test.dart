import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tiltap/core/constants.dart';
import 'package:tiltap/core/formatters.dart';
import 'package:tiltap/core/strings.dart';
import 'package:tiltap/data/models/game_state.dart';
import 'package:tiltap/data/repositories/save_repository.dart';
import 'package:tiltap/logic/game_controller.dart';
import 'package:tiltap/logic/upgrades_catalog.dart';
import 'package:tiltap/services/notification_service.dart';

class _FixedRoll implements Random {
  _FixedRoll(this.roll);

  final double roll;

  @override
  double nextDouble() => roll;

  @override
  bool nextBool() => roll >= .5;

  @override
  int nextInt(int max) => (roll * max).floor();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final start = DateTime(2026, 12, 9, 13);
  late DateTime now;
  late GameState initial;
  late SaveRepository saves;

  setUp(() {
    now = start;
    initial = GameState.fresh(start)
        .copyWith(onboardingDone: true, hapticsEnabled: false);
  });

  Future<GameController> open(GameState state, {double roll = .5}) async {
    SharedPreferences.setMockInitialValues(
        {GameConstants.saveKey: jsonEncode(state.toJson())});
    saves = SaveRepository(await SharedPreferences.getInstance());
    final game = GameController(
        saves: saves,
        notifications: NotificationService(),
        clock: () => now,
        random: _FixedRoll(roll));
    addTearDown(game.dispose);
    game.onAppResumed();
    return game;
  }

  test(
      'first purchase costs exactly 150 and unlocks after 150 non-critical taps',
      () async {
    final game = await open(initial);
    for (var tap = 1; tap <= 150; tap++) {
      now = now.add(const Duration(milliseconds: 250));
      game.tap(Offset.zero);
      if (tap == 99) expect(game.playerLevel, 1);
      if (tap == 100) {
        expect(game.playerLevel, 2);
        expect(game.newlyUnlockedUpgradeIds, [GameConstants.critClaw]);
      }
      if (tap == 149) expect(game.buyUpgrade(GameConstants.tapPower), isFalse);
    }
    expect(game.coins, 150);
    expect(game.playerLevel, 2);
    expect(game.buyUpgrade(GameConstants.tapPower), isTrue);
    expect(game.coins, 0);
    expect(game.tapGain, 2);
    expect(game.totalTaps, 150);

    for (var tap = 151; tap <= 300; tap++) {
      now = now.add(const Duration(milliseconds: 250));
      game.tap(Offset.zero);
    }
    expect(game.playerLevel, 3);
    expect(game.newlyUnlockedUpgradeIds, [GameConstants.autoPaw]);
    game.onAppPaused();
    await Future<void>.delayed(Duration.zero);
    expect(saves.load(now).notifiedLevel, 3);
    final resumed = GameController(
      saves: saves,
      notifications: NotificationService(),
      clock: () => now,
    );
    addTearDown(resumed.dispose);
    resumed.onAppResumed();
    expect(resumed.playerLevel, 3);
    expect(resumed.newlyUnlockedUpgradeIds, isEmpty);
  });

  test('critical coins cannot bypass the 150-tap gate', () async {
    final game = await open(
        initial.copyWith(totalTaps: 148, notifiedLevel: 2, coins: 148),
        roll: 0);
    game.tap(Offset.zero);
    expect(game.tapEvents.value!.isCritical, isTrue);
    expect(game.coins, 153);
    expect(game.buyUpgrade(GameConstants.tapPower), isFalse);
    game.tap(Offset.zero);
    expect(game.buyUpgrade(GameConstants.tapPower), isTrue);
  });

  for (final upgrade in upgradesCatalog.values) {
    test('${upgrade.id} honors its XP gate, price, deduction, and save',
        () async {
      final threshold = upgrade.id == GameConstants.tapPower
          ? GameConstants.firstUpgradeTaps
          : GameConstants.xpThresholds[upgrade.unlockLevel - 1];
      final locked = await open(
          initial.copyWith(totalTaps: threshold - 1, coins: 1000000));
      expect(locked.buyUpgrade(upgrade.id), isFalse);
      expect(locked.coins, 1000000);
      locked.onAppPaused();
      await Future<void>.delayed(Duration.zero);

      final cost = upgrade.cost(0).toDouble();
      final short =
          await open(initial.copyWith(totalTaps: threshold, coins: cost - 1));
      expect(short.buyUpgrade(upgrade.id), isFalse);
      short.onAppPaused();
      await Future<void>.delayed(Duration.zero);

      final game =
          await open(initial.copyWith(totalTaps: threshold, coins: cost));
      expect(game.buyUpgrade(upgrade.id), isTrue);
      expect(game.coins, 0);
      expect(game.totalTaps, threshold);
      game.onAppPaused();
      await Future<void>.delayed(Duration.zero);
      expect(saves.load(now).upgrades[upgrade.id], 1);
    });
  }

  test('exchange converts coins and never overspends', () async {
    final insufficient = await open(initial.copyWith(coins: 2999));
    expect(insufficient.exchangeTopaz(GameConstants.exchangeSingle), 0);
    insufficient.onAppPaused();
    await Future<void>.delayed(Duration.zero);

    final game = await open(initial.copyWith(coins: 10000, topazes: 3));
    expect(game.exchangeTopaz(GameConstants.exchangeBulk), 0);
    expect(game.exchangeTopaz(GameConstants.exchangeSingle), 1);
    expect(game.coins, 7000);
    expect(game.topazes, 4);
    game.onAppPaused();
    await Future<void>.delayed(Duration.zero);

    final max = await open(initial.copyWith(coins: 10000, topazes: 3));
    expect(max.exchangeTopaz(GameConstants.exchangeMax), 3);
    expect(max.coins, 1000);
    expect(max.topazes, 6);
  });

  test('skins start classic and a roll buys, selects, and saves a new skin',
      () async {
    final game = await open(initial.copyWith(topazes: 10));
    expect(game.selectedSkin, GameConstants.defaultSkin);
    expect(game.ownsSkin(GameConstants.defaultSkin), isTrue);
    expect(game.canRoll(GameConstants.skinCommon), isTrue);

    final result = game.rollSkin(GameConstants.skinCommon);
    expect(result.skinId, 'schoolboy');
    expect(result.duplicate, isFalse);
    expect(result.refund, 0);
    expect(game.topazes, 0);
    expect(game.ownsSkin('schoolboy'), isTrue);
    expect(game.selectedSkin, 'schoolboy');
    game.onAppPaused();
    await Future<void>.delayed(Duration.zero);
    expect(saves.load(now).ownedSkins, contains('schoolboy'));
    expect(saves.load(now).selectedSkin, 'schoolboy');
  });

  test('duplicate roll refunds 75 percent of the price', () async {
    final game = await open(initial.copyWith(topazes: 10, ownedSkins: {
      GameConstants.defaultSkin,
      'fried',
      'schoolboy',
    }));
    final result = game.rollSkin(GameConstants.skinCommon);
    expect(result.skinId, 'schoolboy');
    expect(result.duplicate, isTrue);
    expect(result.refund, 7);
    expect(game.topazes, 7);
    expect(game.ownedSkins.length, 3);
  });

  test('christmas skin is free before the deadline and locked after it',
      () async {
    final game = await open(initial);
    expect(game.isChristmasAvailable, isTrue);
    game.claimChristmasSkin();
    expect(game.ownsSkin(GameConstants.christmasSkinId), isTrue);
    expect(game.selectedSkin, GameConstants.christmasSkinId);
    expect(game.isChristmasAvailable, isFalse);

    now = DateTime(2027, 1, 2);
    final late = await open(initial);
    expect(late.isChristmasAvailable, isFalse);
    late.claimChristmasSkin();
    expect(late.ownsSkin(GameConstants.christmasSkinId), isFalse);
  });

  test(
      'buffs stack, power the correct income, extend with the clock, and expire',
      () async {
    final game =
        await open(initial.copyWith(topazes: 300, totalTaps: 5500, upgrades: {
      GameConstants.autoPaw: 2,
      GameConstants.buffClock: 10,
      GameConstants.purrMult: 1,
      GameConstants.legendaryPurr: 1,
    }));
    expect(game.buyBuff(GameConstants.goldenPaw), isTrue);
    expect(game.buffSecondsLeft(GameConstants.goldenPaw), 120);
    now = now.add(const Duration(seconds: 1));
    expect(game.buyBuff(GameConstants.goldenPaw), isTrue);
    expect(game.buffSecondsLeft(GameConstants.goldenPaw), 239);
    expect(game.buyBuff(GameConstants.purrStorm), isTrue);
    expect(game.tapGain, closeTo(41.25, .0001));
    expect(game.autoRate, closeTo(8.25, .0001));
    expect(game.buyBuff(GameConstants.luckyWhisker), isTrue);
    expect(game.critChance, 1);

    for (var extend = 0; extend < 12; extend++) {
      expect(game.buyBuff(GameConstants.goldenPaw), isTrue);
    }
    expect(game.buyBuff(GameConstants.goldenPaw), isTrue);
    expect(game.buffSecondsLeft(GameConstants.goldenPaw), 1799);
    expect(game.buyBuff(GameConstants.goldenPaw), isTrue);
    expect(game.buffSecondsLeft(GameConstants.goldenPaw), 1800);
    expect(game.buyBuff(GameConstants.goldenPaw), isFalse);
    game.onAppPaused();
    now = now.add(const Duration(minutes: 31));
    game.onAppResumed();
    expect(game.buffSecondsLeft(GameConstants.goldenPaw), 0);
    expect(game.buffSecondsLeft(GameConstants.purrStorm), 0);
    expect(game.critChance, .05);
    expect(game.pendingOffline!.coins, closeTo(2.75 * 31 * 60 * .5, .0001));
  });

  test('offline reward is capped and claimed exactly once even across restarts',
      () async {
    now = now.add(const Duration(hours: 10));
    final game = await open(
        initial.copyWith(totalTaps: 300, upgrades: {GameConstants.autoPaw: 1}));
    expect(game.pendingOffline!.duration, const Duration(hours: 8));
    expect(game.pendingOffline!.coins, 14400);
    expect(game.coins, 0);
    game.onAppPaused();
    await Future<void>.delayed(Duration.zero);

    final relaunched = GameController(
        saves: saves, notifications: NotificationService(), clock: () => now);
    addTearDown(relaunched.dispose);
    relaunched.onAppResumed();
    expect(relaunched.pendingOffline!.coins, 14400);
    relaunched.collectOffline();
    relaunched.collectOffline();
    expect(relaunched.totalTaps, 300);
    expect(relaunched.coins, 14400);
    relaunched.onAppPaused();
    await Future<void>.delayed(Duration.zero);
    expect(saves.load(now).pendingOffline, isNull);
    expect(saves.load(now).coins, 14400);
  });

  test(
      'offline efficiency and upgraded cap apply; backwards time gives nothing',
      () async {
    now = now.add(const Duration(hours: 14));
    final game = await open(initial.copyWith(totalTaps: 3000, upgrades: {
      GameConstants.autoPaw: 1,
      GameConstants.cozyBed: 2,
      GameConstants.warmBlanket: 2,
    }));
    expect(game.pendingOffline!.duration, const Duration(hours: 12));
    expect(game.pendingOffline!.coins, 12 * 3600 * .6);
    game.collectOffline();
    game.onAppPaused();
    now = start;
    game.onAppResumed();
    expect(game.pendingOffline, isNull);
    expect(game.coins, 12 * 3600 * .6);
  });

  test('reset replaces the whole save and invalid v1 data recovers', () async {
    final game = await open(initial.copyWith(
      catName: 'Рысь',
      coins: 50,
      topazes: 1,
      totalTaps: 5500,
      paletteId: GameConstants.night,
      themeMode: ThemeMode.dark,
      activeBuffs: {
        GameConstants.goldenPaw: now.add(const Duration(seconds: 45))
      },
      selectedSkin: 'fried',
      ownedSkins: {'fried', 'boss'},
    ));
    await game.resetProgress();
    expect(game.onboardingDone, isFalse);
    expect(saves.load(now).catName, AppStrings.catNameHint);
    expect(saves.load(now).totalTaps, 0);
    expect(saves.load(now).coins, 0);
    expect(saves.load(now).activeBuffs, isEmpty);
    expect(saves.load(now).ownedSkins, {GameConstants.defaultSkin});
    expect(saves.load(now).selectedSkin, GameConstants.defaultSkin);
    expect(saves.load(now).themeMode, ThemeMode.system);

    for (final invalid in ['{', '[]', '{"version":99,"coins":700}']) {
      SharedPreferences.setMockInitialValues({GameConstants.saveKey: invalid});
      final recovery =
          SaveRepository(await SharedPreferences.getInstance()).load(now);
      expect(recovery.coins, 0);
      expect(recovery.onboardingDone, isFalse);
    }
  });

  test(
      'currency format and the 16-character limit handle large values and emoji',
      () {
    expect(formatCoins(999.9), '999');
    expect(formatCoins(1234), '1.2K');
    expect(formatCoins(1e15), '1aa');
    expect(formatCoins(1e18), '1ab');
    expect(formatDuration(366), '06:06');
    expect(normalizeCatName('   '), AppStrings.catNameHint);
    const emoji = '👨‍👩‍👧‍👦';
    expect(normalizeCatName('$emoji${'a' * 16}'), '$emoji${'a' * 15}');
  });
}
