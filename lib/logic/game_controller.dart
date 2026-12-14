import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/formatters.dart';
import '../core/strings.dart';
import '../data/models/buff_def.dart';
import '../data/models/game_state.dart';
import '../data/models/offline_reward.dart';
import '../data/repositories/save_repository.dart';
import '../services/haptics.dart';
import '../services/notification_service.dart';
import 'buffs_catalog.dart';
import 'offline_calculator.dart';
import 'tap_rate_guard.dart';
import 'upgrades_catalog.dart';

int levelForTaps(int totalTaps) {
  final thresholds = GameConstants.xpThresholds;
  for (var index = thresholds.length - 1; index > 0; index--) {
    if (totalTaps >= thresholds[index]) return index + 1;
  }
  return 1;
}

class TapEvent {
  const TapEvent({
    required this.position,
    required this.gain,
    required this.isCritical,
  });

  final Offset position;
  final double gain;
  final bool isCritical;
}

class GameController extends ChangeNotifier {
  GameController({
    required SaveRepository saves,
    required NotificationService notifications,
    DateTime Function()? clock,
    math.Random? random,
  })  : _saves = saves,
        _notifications = notifications,
        _clock = clock ?? DateTime.now,
        _random = random ?? math.Random() {
    _state = _saves.load(_clock());
  }

  final SaveRepository _saves;
  final NotificationService _notifications;
  final DateTime Function() _clock;
  final math.Random _random;
  final _guard = TapRateGuard();
  final _tapEvents = ValueNotifier<TapEvent?>(null);
  late GameState _state;
  DateTime? _lastTick;
  Timer? _ticker;
  Timer? _saveDebounce;
  Timer? _saveCheckpoint;
  List<String> _newlyUnlocked = const [];
  bool _active = false;
  bool _disposed = false;
  int _notificationRequest = 0;

  ValueListenable<TapEvent?> get tapEvents => _tapEvents;
  double get coins => _state.coins;
  int get topazes => _state.topazes;
  String get catName => _state.catName;
  String get paletteId => _state.paletteId;
  ThemeMode get themeMode => _state.themeMode;
  bool get onboardingDone => _state.onboardingDone;
  bool get notificationsEnabled => _state.notificationsEnabled;
  bool get hapticsEnabled => _state.hapticsEnabled;
  String get selectedSkin => _state.selectedSkin;
  bool get isForeground => _active;
  OfflineReward? get pendingOffline => _state.pendingOffline;

  int get totalTaps => _state.totalTaps;
  int get playerLevel => levelForTaps(totalTaps);
  int get xpForCurrentLevel => GameConstants.xpThresholds[playerLevel - 1];
  int get xpForNextLevel => GameConstants
      .xpThresholds[math.min(playerLevel, GameConstants.maxLevel - 1)];
  double get levelProgress => playerLevel == GameConstants.maxLevel
      ? 1
      : (totalTaps - xpForCurrentLevel) / (xpForNextLevel - xpForCurrentLevel);
  List<String> get newlyUnlockedUpgradeIds => _newlyUnlocked;
  bool get isAutoclickerBlocked => _guard.isBlocked;
  int get autoclickerSecondsLeft => _guard.secondsLeft(_clock());

  int upgradeLevel(String id) => _state.upgrades[id] ?? 0;

  double get _incomeMultiplier =>
      _purr(upgradeLevel(GameConstants.purrMult)) *
      _legendary(upgradeLevel(GameConstants.legendaryPurr));
  double get _stormMultiplier => _isBuffActive(GameConstants.purrStorm)
      ? GameConstants.purrStormMultiplier.toDouble()
      : 1;

  double get tapGain =>
      _tapPower(upgradeLevel(GameConstants.tapPower)) *
      (1 + _collar(upgradeLevel(GameConstants.coinCollar))) *
      _incomeMultiplier *
      _stormMultiplier *
      (_isBuffActive(GameConstants.goldenPaw)
          ? GameConstants.goldenPawMultiplier
          : 1);

  double get autoRateBase =>
      _autoPaw(upgradeLevel(GameConstants.autoPaw)) * _incomeMultiplier;
  double get autoRate => autoRateBase * _stormMultiplier;
  double get critChance => _isBuffActive(GameConstants.luckyWhisker)
      ? 1
      : _critChance(upgradeLevel(GameConstants.critClaw));
  int get critMult => _critPower(upgradeLevel(GameConstants.sharpClaw));
  double get offlineEfficiency =>
      _offlineEff(upgradeLevel(GameConstants.warmBlanket));
  int get offlineCapHours => _offlineCap(upgradeLevel(GameConstants.cozyBed));
  double get buffDurationMult =>
      1 + _buffClock(upgradeLevel(GameConstants.buffClock));

  static double _tapPower(int level) =>
      GameConstants.baseTap + GameConstants.tapPowerPerLevel * level;
  static double _critChance(int level) => math.min(
        GameConstants.baseCritChance + GameConstants.critChancePerLevel * level,
        GameConstants.maxCritChance,
      );
  static double _autoPaw(int level) => GameConstants.autoCoinsPerLevel * level;
  static double _collar(int level) => GameConstants.collarBonusPerLevel * level;
  static double _offlineEff(int level) => math.min(
        GameConstants.baseOfflineEfficiency +
            GameConstants.offlineEfficiencyPerLevel * level,
        GameConstants.maxOfflineEfficiency,
      );
  static double _purr(int level) =>
      math.pow(GameConstants.purrMultiplierPerLevel, level).toDouble();
  static int _critPower(int level) =>
      GameConstants.baseCritMultiplier +
      GameConstants.critMultiplierPerLevel * level;
  static int _offlineCap(int level) =>
      GameConstants.baseOfflineHours +
      GameConstants.offlineHoursPerLevel * level;
  static double _buffClock(int level) =>
      GameConstants.buffDurationPerLevel * level;
  static double _legendary(int level) =>
      math.pow(GameConstants.legendaryMultiplierPerLevel, level).toDouble();

  String upgradeEffect(String id, int level) => switch (id) {
        GameConstants.tapPower =>
          AppStrings.coinsPerTap(_tapPower(level).round()),
        GameConstants.critClaw =>
          AppStrings.critChance((_critChance(level) * 100).round()),
        GameConstants.autoPaw =>
          AppStrings.autoUpgrade(formatRate(_autoPaw(level))),
        GameConstants.coinCollar =>
          AppStrings.tapBonus((_collar(level) * 100).round()),
        GameConstants.warmBlanket =>
          AppStrings.offlineEfficiency((_offlineEff(level) * 100).round()),
        GameConstants.purrMult =>
          AppStrings.incomeMultiplier(_purr(level).toStringAsFixed(2)),
        GameConstants.sharpClaw => AppStrings.critMultiplier(_critPower(level)),
        GameConstants.cozyBed => AppStrings.offlineHours(_offlineCap(level)),
        GameConstants.buffClock =>
          AppStrings.durationBonus((_buffClock(level) * 100).round()),
        GameConstants.legendaryPurr =>
          AppStrings.incomeMultiplier(_legendary(level).toStringAsFixed(2)),
        _ => '',
      };

  void tap(Offset localPosition) {
    if (isAutoclickerBlocked || !_active || !onboardingDone) return;
    final now = _clock();
    if (!_guard.acceptTap(now)) {
      GameHaptics.blocked(hapticsEnabled);
      notifyListeners();
      return;
    }

    _advanceTime(now);
    final critical = _random.nextDouble() < critChance;
    final gain = tapGain * (critical ? critMult : 1);
    final previousLevel = playerLevel;
    _state = _state.copyWith(totalTaps: totalTaps + 1);
    _earn(gain);

    final level = playerLevel;
    if (level > previousLevel && level > _state.notifiedLevel) {
      _newlyUnlocked = List.unmodifiable(upgradesCatalog.values
          .where((upgrade) =>
              upgrade.unlockLevel > _state.notifiedLevel &&
              upgrade.unlockLevel <= level)
          .map((upgrade) => upgrade.id));
      _state = _state.copyWith(notifiedLevel: level);
    }
    _tapEvents.value =
        TapEvent(position: localPosition, gain: gain, isCritical: critical);
    GameHaptics.tap(enabled: hapticsEnabled, critical: critical);
    _changed();
  }

  bool canBuyUpgrade(String id) {
    final def = upgradesCatalog[id];
    final level = upgradeLevel(id);
    return def != null &&
        playerLevel >= def.unlockLevel &&
        level < def.maxLevel &&
        (id != GameConstants.tapPower ||
            totalTaps >= GameConstants.firstUpgradeTaps) &&
        coins >= def.cost(level);
  }

  bool buyUpgrade(String id) {
    if (!canBuyUpgrade(id)) return false;
    _advanceTime(_clock());
    final def = upgradesCatalog[id]!;
    final level = upgradeLevel(id);
    _state = _state.copyWith(
      coins: coins - def.cost(level),
      upgrades: {..._state.upgrades, id: level + 1},
    );
    GameHaptics.selection(hapticsEnabled);
    _changed();
    return true;
  }

  int get maxExchangeTopazes => math.min(
        (coins / GameConstants.coinsPerTopaz).floor(),
        GameConstants.maxTopazBalance - topazes,
      );

  int exchangeTopaz(int count) {
    final amount = switch (count) {
      GameConstants.exchangeMax => maxExchangeTopazes,
      GameConstants.exchangeSingle || GameConstants.exchangeBulk => count,
      _ => 0,
    };
    if (amount <= 0 || amount > maxExchangeTopazes) return 0;
    _state = _state.copyWith(
      coins:
          math.max(0, coins - amount.toDouble() * GameConstants.coinsPerTopaz),
      topazes: topazes + amount,
    );
    GameHaptics.selection(hapticsEnabled);
    _changed();
    return amount;
  }

  bool _isBuffActive(String id) =>
      _state.activeBuffs[id]?.isAfter(_clock()) ?? false;

  int buffSecondsLeft(String id) {
    final timeLeft = _state.activeBuffs[id]?.difference(_clock());
    if (timeLeft == null || timeLeft <= Duration.zero) return 0;
    return (timeLeft.inMicroseconds / Duration.microsecondsPerSecond).ceil();
  }

  Duration buffDuration(BuffDef buff) => buff.duration * buffDurationMult;

  bool canBuyBuff(String id) {
    final def = buffsCatalog[id];
    return def != null &&
        topazes >= def.price &&
        (_state.activeBuffs[id]?.difference(_clock()) ?? Duration.zero) <
            GameConstants.maxBuffDuration;
  }

  bool buyBuff(String id) {
    if (!canBuyBuff(id)) return false;
    final now = _clock();
    _advanceTime(now);
    final def = buffsCatalog[id]!;
    _state = _state.copyWith(topazes: topazes - def.price);
    final base = _state.activeBuffs[id] ?? now;
    final extended = base.add(buffDuration(def));
    final cap = now.add(GameConstants.maxBuffDuration);
    _state = _state.copyWith(activeBuffs: {
      ..._state.activeBuffs,
      id: extended.isBefore(cap) ? extended : cap
    });
    GameHaptics.selection(hapticsEnabled);
    _changed();
    return true;
  }

  // ---- Скины ----

  bool ownsSkin(String id) => _state.ownedSkins.contains(id);
  Iterable<String> get ownedSkins => _state.ownedSkins;

  bool get isChristmasAvailable {
    if (ownsSkin(GameConstants.christmasSkinId)) return false;
    final deadline = DateTime.tryParse(GameConstants.christmasLastDay);
    return deadline != null && _clock().isBefore(deadline);
  }

  void selectSkin(String id) {
    if (!ownsSkin(id) || id == selectedSkin) return;
    _state = _state.copyWith(selectedSkin: id);
    GameHaptics.selection(hapticsEnabled);
    _changed();
  }

  void claimChristmasSkin() {
    if (!isChristmasAvailable) return;
    _state = _state.copyWith(
      ownedSkins: {..._state.ownedSkins, GameConstants.christmasSkinId},
      selectedSkin: GameConstants.christmasSkinId,
    );
    GameHaptics.selection(hapticsEnabled);
    _commit();
  }

  bool canRoll(String rarity) =>
      GameConstants.rollPrices.containsKey(rarity) &&
      topazes >= GameConstants.rollPrices[rarity]! &&
      _rollableSkins(rarity).isNotEmpty;

  List<String> _rollableSkins(String rarity) => GameConstants.skins.entries
      .where((entry) => entry.value.$2 == rarity && entry.value.$3)
      .map((entry) => entry.key)
      .toList();

  /// Ролл редкости из [rarity]: возвращает (id скина, дубликат?, возврат топазов).
  /// Скин выбирается равномерно из всех роллируемых скинов этой редкости;
  /// дубликат не выдаётся, вместо этого возвращается [duplicateRefundPercent].
  ({String skinId, bool duplicate, int refund}) rollSkin(String rarity) {
    if (!canRoll(rarity)) return (skinId: '', duplicate: false, refund: 0);
    final pool = _rollableSkins(rarity);
    final rolled = pool[_random.nextInt(pool.length)];
    final price = GameConstants.rollPrices[rarity]!;
    _state = _state.copyWith(topazes: topazes - price);
    if (ownsSkin(rolled)) {
      final refund = price * GameConstants.duplicateRefundPercent ~/ 100;
      _state = _state.copyWith(topazes: topazes + refund);
      GameHaptics.selection(hapticsEnabled);
      _commit();
      return (skinId: rolled, duplicate: true, refund: refund);
    }
    _state = _state.copyWith(
      ownedSkins: {..._state.ownedSkins, rolled},
      selectedSkin: rolled,
    );
    GameHaptics.selection(hapticsEnabled);
    _commit();
    return (skinId: rolled, duplicate: false, refund: 0);
  }

  void setName(String name) {
    final normalized = normalizeCatName(name);
    if (normalized == catName) return;
    _state = _state.copyWith(catName: normalized);
    _changed();
    _updateReminder();
  }

  void completeOnboarding(String name) {
    if (onboardingDone) return;
    _state =
        _state.copyWith(catName: normalizeCatName(name), onboardingDone: true);
    _commit();
    _updateReminder();
  }

  void setPalette(String id) {
    if (id == paletteId || !GameConstants.paletteSeeds.containsKey(id)) return;
    _state = _state.copyWith(paletteId: id);
    _changed();
  }

  void setThemeMode(ThemeMode mode) {
    if (mode == themeMode) return;
    _state = _state.copyWith(themeMode: mode);
    _changed();
  }

  Future<bool> shouldExplainNotificationPermission() async =>
      !_state.notificationPermissionAsked &&
      !await _notifications.areNotificationsAllowed();

  Future<bool> setNotificationsEnabled(bool enabled) async {
    final request = ++_notificationRequest;
    if (enabled && !await _notifications.areNotificationsAllowed()) {
      if (_disposed || request != _notificationRequest) return false;
      if (_state.notificationPermissionAsked) return false;
      _state = _state.copyWith(notificationPermissionAsked: true);
      _commit();
      if (!await _notifications.requestPermission()) return false;
    }
    if (_disposed || request != _notificationRequest) return false;
    _state = _state.copyWith(notificationsEnabled: enabled);
    _commit();
    _updateReminder();
    return true;
  }

  void setHapticsEnabled(bool enabled) {
    if (enabled == hapticsEnabled) return;
    _state = _state.copyWith(hapticsEnabled: enabled);
    _changed();
  }

  bool dismissAutoclicker() {
    if (!_guard.release(_clock())) return false;
    notifyListeners();
    return true;
  }

  void collectOffline() {
    final reward = pendingOffline;
    if (reward == null) return;
    _earn(reward.coins);
    _state = _state.copyWith(clearPendingOffline: true);
    _commit();
  }

  Future<void> resetProgress() async {
    _notificationRequest++;
    final now = _clock();
    _state = GameState.fresh(now,
        notificationPermissionAsked: _state.notificationPermissionAsked);
    _lastTick = _active ? now : null;
    _guard.reset();
    _tapEvents.value = null;
    _newlyUnlocked = const [];
    notifyListeners();
    await Future.wait([
      _flushSave(),
      _notifications.updateReminder(enabled: false, catName: catName),
    ]);
  }

  void onAppResumed() {
    if (_active) return;
    _active = true;
    final now = _clock();
    if (onboardingDone) {
      final reward = calculateOffline(
        now: now,
        lastSeen: _state.lastSeen,
        cap: Duration(hours: offlineCapHours),
        autoRate: autoRateBase,
        efficiency: offlineEfficiency,
      );
      if (reward.coins > 0) {
        if (reward.duration >= GameConstants.offlineDialogThreshold) {
          _state = _state.copyWith(
              pendingOffline: pendingOffline?.plus(reward) ?? reward);
        } else {
          _earn(reward.coins);
        }
      }
    }
    final today = localDateKey(now.toLocal());
    _state = _state.copyWith(
      lastSeen: now,
      lastPushDate:
          now.toLocal().hour >= GameConstants.reminderHour ? today : null,
    );
    _lastTick = now;
    _advanceTime(now);
    _ticker = Timer.periodic(GameConstants.tickInterval, (_) => _tick());
    _commit();
    _updateReminder();
  }

  void onAppPaused() {
    if (_active) {
      final now = _clock();
      _advanceTime(now);
      _active = false;
      _ticker?.cancel();
      _ticker = null;
      _lastTick = null;
      _state = _state.copyWith(lastSeen: now);
    }
    unawaited(_flushSave());
  }

  void _tick() {
    final changed = _advanceTime(_clock());
    if (changed) {
      _changed(passive: true);
    } else if (isAutoclickerBlocked || _state.activeBuffs.isNotEmpty) {
      notifyListeners();
    }
  }

  bool _advanceTime(DateTime now) {
    final previous = _lastTick;
    if (!_active || previous == null) return false;
    _lastTick = now;
    final elapsed = now
        .difference(previous)
        .inMicroseconds
        .clamp(0, GameConstants.maxTickDelta.inMicroseconds);
    final base = autoRateBase;
    if (base > 0 && elapsed > 0) {
      final start = now.subtract(Duration(microseconds: elapsed));
      final stormEnd = _state.activeBuffs[GameConstants.purrStorm];
      final boosted =
          stormEnd?.difference(start).inMicroseconds.clamp(0, elapsed) ?? 0;
      final income =
          base * (elapsed + boosted * (GameConstants.purrStormMultiplier - 1));
      _earn(income / Duration.microsecondsPerSecond);
    }

    final expired = _state.activeBuffs.values.any((end) => !end.isAfter(now));
    if (expired) {
      _state = _state.copyWith(activeBuffs: {
        for (final entry in _state.activeBuffs.entries)
          if (entry.value.isAfter(now)) entry.key: entry.value,
      });
    }
    return expired || (base > 0 && elapsed > 0);
  }

  void _earn(double amount) {
    _state = _state.copyWith(
      coins: math.min(double.maxFinite, coins + amount),
      totalCoinsEarned:
          math.min(double.maxFinite, _state.totalCoinsEarned + amount),
    );
  }

  void _updateReminder() => unawaited(_notifications.updateReminder(
      enabled: notificationsEnabled, catName: catName));

  void _changed({bool passive = false}) {
    if (_active) _state = _state.copyWith(lastSeen: _clock());
    if (!passive || _saveDebounce == null) {
      _saveDebounce?.cancel();
      _saveDebounce =
          Timer(GameConstants.saveDebounce, () => unawaited(_flushSave()));
    }
    // Continuous taps and passive income must not defer the write indefinitely.
    _saveCheckpoint ??=
        Timer(GameConstants.saveCheckpoint, () => unawaited(_flushSave()));
    notifyListeners();
  }

  void _commit() {
    if (_active) _state = _state.copyWith(lastSeen: _clock());
    unawaited(_flushSave());
    notifyListeners();
  }

  Future<void> _flushSave() async {
    _saveDebounce?.cancel();
    _saveDebounce = null;
    _saveCheckpoint?.cancel();
    _saveCheckpoint = null;
    try {
      await _saves.save(_state);
    } on Exception catch (error) {
      debugPrint('Save: $error');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    _saveDebounce?.cancel();
    _saveCheckpoint?.cancel();
    _tapEvents.dispose();
    super.dispose();
  }
}
