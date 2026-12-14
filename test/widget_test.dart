import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tiltap/app.dart';
import 'package:tiltap/core/app_theme.dart';
import 'package:tiltap/core/constants.dart';
import 'package:tiltap/core/strings.dart';
import 'package:tiltap/data/models/game_state.dart';
import 'package:tiltap/data/repositories/save_repository.dart';
import 'package:tiltap/logic/game_controller.dart';
import 'package:tiltap/services/notification_service.dart';
import 'package:tiltap/ui/widgets/cat_tapper.dart';

void main() {
  late DateTime now;

  setUp(() => now = DateTime(2026, 12, 9, 13));

  Future<GameController> launch(WidgetTester tester, GameState state) async {
    SharedPreferences.setMockInitialValues(
        {GameConstants.saveKey: jsonEncode(state.toJson())});
    final game = GameController(
      saves: SaveRepository(await SharedPreferences.getInstance()),
      notifications: NotificationService(),
      clock: () => now,
    );
    addTearDown(game.dispose);
    await tester.pumpWidget(
        ChangeNotifierProvider.value(value: game, child: const TiltapApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    return game;
  }

  Future<void> close(WidgetTester tester, GameController game) async {
    game.onAppPaused();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  }

  testWidgets(
      'first launch accepts an empty name, taps, and exposes all four tabs',
      (tester) async {
    final game = await launch(
        tester, GameState.fresh(now).copyWith(hapticsEnabled: false));
    expect(find.text(AppStrings.onboardingTitle), findsOneWidget);
    await tester.tap(find.text(AppStrings.continueLabel));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(game.catName, AppStrings.catNameHint);
    expect(find.text(AppStrings.onboardingTitle), findsNothing);
    expect(find.bySemanticsLabel(AppStrings.settings), findsOneWidget);
    await tester.tap(find.byType(CatTapper));
    await tester.pump(const Duration(milliseconds: 100));
    expect(game.totalTaps, 1);
    expect(game.coins, greaterThanOrEqualTo(1));
    await tester
        .tap(find.widgetWithText(NavigationDestination, AppStrings.tabShop));
    await tester.pump();
    expect(find.text(AppStrings.exchangeRate), findsOneWidget);
    await tester.tap(
        find.widgetWithText(NavigationDestination, AppStrings.tabUpgrades));
    await tester.pump();
    expect(find.text(AppStrings.upgradeNames[GameConstants.tapPower]!),
        findsOneWidget);
    await tester
        .tap(find.widgetWithText(NavigationDestination, AppStrings.tabSkins));
    await tester.pump();
    expect(find.text(AppStrings.skinsTitle), findsOneWidget);
    expect(find.text(AppStrings.rollSection), findsOneWidget);
    await close(tester, game);
  });

  testWidgets('level-up action switches to upgrades and exposes the new card',
      (tester) async {
    final game = await launch(
        tester,
        GameState.fresh(now).copyWith(
          onboardingDone: true,
          hapticsEnabled: false,
          totalTaps: 5499,
          notifiedLevel: 9,
          coins: 50000,
        ));
    await tester.tap(find.byType(CatTapper));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.textContaining('Уровень 10! Открыто: Легендарное мурчание'),
        findsOneWidget);
    await tester.tap(find.text(AppStrings.open));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        1);
    expect(
        find
            .text(AppStrings.upgradeNames[GameConstants.legendaryPurr]!)
            .hitTestable(),
        findsOneWidget);
    await close(tester, game);
  });

  testWidgets('settings applies all six dark palettes and confirms a reset',
      (tester) async {
    final game = await launch(
        tester,
        GameState.fresh(now).copyWith(
          onboardingDone: true,
          hapticsEnabled: false,
          totalTaps: 300,
          coins: 123,
        ));
    await tester.tap(find.byTooltip(AppStrings.settings));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    await tester.tap(find.text(AppStrings.themeDark));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    for (final palette in AppStrings.paletteNames.entries) {
      await tester.tap(find.bySemanticsLabel(palette.value));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      final theme = Theme.of(tester.element(find.text(AppStrings.themeTitle)));
      expect(game.paletteId, palette.key);
      expect(theme.colorScheme, AppTheme.colors(palette.key, Brightness.dark));
    }

    await tester.tap(find.text(AppStrings.themeLight));
    await tester.pump();
    expect(game.themeMode, ThemeMode.light);
    await tester.tap(find.text(AppStrings.themeSystem));
    await tester.pump();
    expect(game.themeMode, ThemeMode.system);

    final reset = find.text(AppStrings.resetTitle);
    await tester.ensureVisible(reset);
    await tester.pump();
    await tester.tap(reset);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text(AppStrings.resetBody), findsOneWidget);
    expect(game.totalTaps, 300);
    await tester.tap(find.text(AppStrings.resetConfirm));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text(AppStrings.onboardingTitle), findsOneWidget);
    expect(game.totalTaps, 0);
    expect(game.coins, 0);
    await close(tester, game);
  });

  testWidgets(
      '21st tap blocks XP, keeps auto coins, survives Back and pause, and can retrigger',
      (tester) async {
    final game = await launch(
        tester,
        GameState.fresh(now).copyWith(
          onboardingDone: true,
          hapticsEnabled: false,
          totalTaps: 300,
          notifiedLevel: 3,
          upgrades: {GameConstants.autoPaw: 1},
        ));
    final cat = find.byType(CatTapper);
    for (var i = 0; i < 20; i++) {
      now = now.add(const Duration(milliseconds: 47));
      await tester.tap(cat);
      await tester.pump(const Duration(milliseconds: 47));
    }
    expect(game.totalTaps, 320);
    expect(find.text(AppStrings.autoclickerTitle), findsNothing);
    await tester.tap(cat);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text(AppStrings.autoclickerTitle), findsOneWidget);
    expect(find.text(AppStrings.autoclickerBody), findsOneWidget);
    expect(
        tester
            .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Стоять… 10'))
            .onPressed,
        isNull);

    final balance = game.coins;
    game.tap(Offset.zero);
    expect(game.totalTaps, 320);
    now = now.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(game.coins, greaterThan(balance));
    expect(find.text(AppStrings.autoclickerWait(9)), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text(AppStrings.autoclickerTitle), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    now = now.add(const Duration(seconds: 15));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.tap(find.text(AppStrings.autoclickerRelease));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(game.isAutoclickerBlocked, isFalse);
    for (var i = 0; i <= 20; i++) {
      now = now.add(const Duration(milliseconds: 40));
      await tester.tap(cat);
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(game.totalTaps, 340);
    expect(find.text(AppStrings.autoclickerTitle), findsOneWidget);
    await close(tester, game);
  });

  testWidgets('skin roll runs the reel and shows the result', (tester) async {
    final game = await launch(
        tester,
        GameState.fresh(now).copyWith(
          onboardingDone: true,
          hapticsEnabled: false,
          topazes: 10,
        ));
    await tester
        .tap(find.widgetWithText(NavigationDestination, AppStrings.tabSkins));
    await tester.pump();
    await tester.tap(find.text(AppStrings.rollButton).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 5000));
    await tester.pump();
    expect(find.textContaining('Выпал:'), findsOneWidget);
    expect(game.topazes, 0);
    await close(tester, game);
  });

  testWidgets('two minutes away shows a one-time reward dialog',
      (tester) async {
    final state = GameState.fresh(now).copyWith(
      onboardingDone: true,
      hapticsEnabled: false,
      totalTaps: 300,
      notifiedLevel: 3,
      upgrades: {GameConstants.autoPaw: 1},
    );
    now = now.add(const Duration(minutes: 2));
    final game = await launch(tester, state);
    expect(find.text(AppStrings.offlineTitle), findsOneWidget);
    expect(find.text(AppStrings.offlineEarned('60')), findsOneWidget);
    await tester.tap(find.text(AppStrings.offlineCollect));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text(AppStrings.offlineTitle), findsNothing);
    expect(game.coins, 60);
    expect(game.pendingOffline, isNull);
    await close(tester, game);
  });
}
