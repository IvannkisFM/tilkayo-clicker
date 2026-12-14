import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/strings.dart';
import '../logic/game_controller.dart';
import '../logic/upgrades_catalog.dart';
import 'pages/game_page.dart';
import 'pages/settings_page.dart';
import 'pages/shop_page.dart';
import 'pages/skins_page.dart';
import 'pages/upgrades_page.dart';
import 'widgets/autoclicker_dialog.dart';
import 'widgets/coin_pill.dart';
import 'widgets/offline_dialog.dart';
import 'widgets/onboarding_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onImageReady});

  final VoidCallback? onImageReady;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final _upgradesKey = GlobalKey<UpgradesPageState>();
  late final GameController _game;
  int _tab = 0;
  List<String> _lastShownUnlocks = const [];
  bool _imageRequested = false;
  bool _dialogScheduled = false;
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    _game = context.read<GameController>();
    _game.addListener(_onGameChanged);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (lifecycle == null || lifecycle == AppLifecycleState.resumed) {
        _game.onAppResumed();
      }
      _queueDialog();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_imageRequested) return;
    _imageRequested = true;
    final skin = GameConstants.skins[_game.selectedSkin];
    precacheImage(AssetImage(skin?.$1 ?? GameConstants.catAsset), context)
        .whenComplete(() => widget.onImageReady?.call());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _game.onAppResumed();
      _queueDialog();
    } else {
      _game.onAppPaused();
    }
  }

  void _onGameChanged() {
    final unlocked = _game.newlyUnlockedUpgradeIds;
    if (!identical(_lastShownUnlocks, unlocked)) {
      _lastShownUnlocks = unlocked;
      if (unlocked.isNotEmpty) _showLevelUp(unlocked);
    }
    if (!_game.onboardingDone && _tab != 0) {
      setState(() => _tab = 0);
      ScaffoldMessenger.of(context).clearSnackBars();
    }
    _queueDialog();
  }

  void _showLevelUp(List<String> unlocked) {
    final names = unlocked.map((id) => upgradesCatalog[id]!.name).join(', ');
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(
            '${AppStrings.levelUpTitle(_game.playerLevel)} ${AppStrings.levelUpUnlocked(names)}'),
        duration: GameConstants.levelUpNotice,
        action: SnackBarAction(
          label: AppStrings.open,
          onPressed: () {
            setState(() => _tab = 1);
            _upgradesKey.currentState?.reveal(unlocked.first);
          },
        ),
      ));
  }

  bool get _needsDialog =>
      !_game.onboardingDone ||
      _game.isAutoclickerBlocked ||
      _game.pendingOffline != null;

  void _queueDialog() {
    if (_dialogOpen ||
        _dialogScheduled ||
        !_game.isForeground ||
        !_needsDialog) {
      return;
    }
    _dialogScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _showDialogIfNeeded());
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _showDialogIfNeeded() async {
    _dialogScheduled = false;
    if (!mounted ||
        !_game.isForeground ||
        !_needsDialog ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final dialog = !_game.onboardingDone
        ? const OnboardingDialog()
        : _game.isAutoclickerBlocked
            ? const AutoclickerDialog()
            : const OfflineDialog();
    _dialogOpen = true;
    await showDialog<void>(
        context: context, barrierDismissible: false, builder: (_) => dialog);
    _dialogOpen = false;
    if (mounted) _queueDialog();
  }

  Future<void> _openSettings() async {
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => const SettingsPage()));
    if (mounted) _queueDialog();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 12, 6),
              child: Row(children: [
                const Expanded(
                  child: Row(children: [
                    Flexible(child: CoinPill(topazes: false)),
                    SizedBox(width: 8),
                    Flexible(child: CoinPill(topazes: true)),
                  ]),
                ),
                const SizedBox(width: 8),
                Tooltip(
                  message: AppStrings.settings,
                  excludeFromSemantics: true,
                  child: Semantics(
                    label: AppStrings.settings,
                    child: IconButton.filledTonal(
                      constraints: const BoxConstraints.tightFor(
                          width: GameConstants.minAppHitSize,
                          height: GameConstants.minAppHitSize),
                      onPressed: _openSettings,
                      icon: const Icon(Icons.settings_outlined),
                    ),
                  ),
                ),
              ]),
            ),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: [
                  TickerMode(enabled: _tab == 0, child: const GamePage()),
                  TickerMode(
                      enabled: _tab == 1,
                      child: UpgradesPage(key: _upgradesKey)),
                  TickerMode(enabled: _tab == 2, child: const ShopPage()),
                  TickerMode(enabled: _tab == 3, child: const SkinsPage()),
                ],
              ),
            ),
          ]),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (index) => setState(() => _tab = index),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.pets), label: AppStrings.tabPlay),
            NavigationDestination(
                icon: Icon(Icons.trending_up), label: AppStrings.tabUpgrades),
            NavigationDestination(
                icon: Icon(Icons.storefront), label: AppStrings.tabShop),
            NavigationDestination(
                icon: Icon(Icons.checkroom), label: AppStrings.tabSkins),
          ],
        ),
      );

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _game.removeListener(_onGameChanged);
    super.dispose();
  }
}
