import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../core/strings.dart';
import 'offline_reward.dart';

class GameState {
  const GameState._({
    required this.coins,
    required this.topazes,
    required this.catName,
    required this.upgrades,
    required this.activeBuffs,
    required this.ownedEffects,
    required this.selectedEffect,
    required this.paletteId,
    required this.themeMode,
    required this.notificationsEnabled,
    required this.notificationPermissionAsked,
    required this.hapticsEnabled,
    required this.onboardingDone,
    required this.lastSeen,
    required this.lastPushDate,
    required this.totalTaps,
    required this.notifiedLevel,
    required this.totalCoinsEarned,
    required this.pendingOffline,
  });

  factory GameState.fresh(DateTime now,
          {bool notificationPermissionAsked = false}) =>
      GameState._(
        coins: GameConstants.startingCoins,
        topazes: GameConstants.startingTopazes,
        catName: AppStrings.catNameHint,
        upgrades: Map.unmodifiable(
            {for (final id in GameConstants.upgrades.keys) id: 0}),
        activeBuffs: const {},
        ownedEffects: const {GameConstants.sparks},
        selectedEffect: GameConstants.sparks,
        paletteId: GameConstants.warm,
        themeMode: ThemeMode.system,
        notificationsEnabled: false,
        notificationPermissionAsked: notificationPermissionAsked,
        hapticsEnabled: true,
        onboardingDone: false,
        lastSeen: now,
        lastPushDate: null,
        totalTaps: 0,
        notifiedLevel: 1,
        totalCoinsEarned: GameConstants.startingCoins,
        pendingOffline: null,
      );

  factory GameState.fromJson(Map<String, dynamic> json, DateTime now) {
    if (json['version'] != GameConstants.saveVersion) {
      return GameState.fresh(now);
    }

    final savedUpgrades = json['upgrades'];
    final upgrades = <String, int>{
      for (final entry in GameConstants.upgrades.entries)
        entry.key: savedUpgrades is Map<String, dynamic>
            ? _nonNegativeInt(savedUpgrades[entry.key]).clamp(0, entry.value.$4)
            : 0,
    };
    final activeBuffs = <String, DateTime>{};
    final savedBuffs = json['activeBuffs'];
    if (savedBuffs is Map<String, dynamic>) {
      for (final entry in savedBuffs.entries) {
        final endsAt = _date(entry.value);
        if (GameConstants.buffs.containsKey(entry.key) &&
            GameConstants.buffs[entry.key]!.$2 > Duration.zero &&
            endsAt != null &&
            endsAt.isAfter(now)) {
          activeBuffs[entry.key] = endsAt;
        }
      }
    }

    final savedEffects = json['ownedEffects'];
    final ownedEffects = {
      GameConstants.sparks,
      if (savedEffects is List)
        ...savedEffects
            .whereType<String>()
            .where(GameConstants.effects.containsKey),
    };
    final selected = json['selectedEffect'];
    final palette = json['paletteId'];
    final catName = json['catName'];
    final lastPushDate = json['lastPushDate'];

    return GameState._(
      coins: _nonNegativeDouble(json['coins']),
      topazes: _nonNegativeInt(json['topazes']),
      catName: catName is String
          ? normalizeCatName(catName)
          : AppStrings.catNameHint,
      upgrades: Map.unmodifiable(upgrades),
      activeBuffs: Map.unmodifiable(activeBuffs),
      ownedEffects: Set.unmodifiable(ownedEffects),
      selectedEffect: selected is String && ownedEffects.contains(selected)
          ? selected
          : GameConstants.sparks,
      paletteId:
          palette is String && GameConstants.paletteSeeds.containsKey(palette)
              ? palette
              : GameConstants.warm,
      themeMode: ThemeMode.values.firstWhere(
        (mode) => mode.name == json['themeMode'],
        orElse: () => ThemeMode.system,
      ),
      notificationsEnabled: json['notificationsEnabled'] == true,
      notificationPermissionAsked: json['notificationPermissionAsked'] == true,
      hapticsEnabled: json['hapticsEnabled'] != false,
      onboardingDone: json['onboardingDone'] == true,
      lastSeen: _date(json['lastSeen']) ?? now,
      lastPushDate: lastPushDate is String ? lastPushDate : null,
      totalTaps: _nonNegativeInt(json['totalTaps']),
      notifiedLevel: _nonNegativeInt(json['notifiedLevel'])
          .clamp(1, GameConstants.maxLevel),
      totalCoinsEarned: _nonNegativeDouble(json['totalCoinsEarned']),
      pendingOffline: OfflineReward.fromJson(json['pendingOffline']),
    );
  }

  final double coins;
  final int topazes;
  final String catName;
  final Map<String, int> upgrades;
  final Map<String, DateTime> activeBuffs;
  final Set<String> ownedEffects;
  final String selectedEffect;
  final String paletteId;
  final ThemeMode themeMode;
  final bool notificationsEnabled;
  final bool notificationPermissionAsked;
  final bool hapticsEnabled;
  final bool onboardingDone;
  final DateTime lastSeen;
  final String? lastPushDate;
  final int totalTaps;
  final int notifiedLevel;
  final double totalCoinsEarned;
  final OfflineReward? pendingOffline;

  GameState copyWith({
    double? coins,
    int? topazes,
    String? catName,
    Map<String, int>? upgrades,
    Map<String, DateTime>? activeBuffs,
    Set<String>? ownedEffects,
    String? selectedEffect,
    String? paletteId,
    ThemeMode? themeMode,
    bool? notificationsEnabled,
    bool? notificationPermissionAsked,
    bool? hapticsEnabled,
    bool? onboardingDone,
    DateTime? lastSeen,
    String? lastPushDate,
    int? totalTaps,
    int? notifiedLevel,
    double? totalCoinsEarned,
    OfflineReward? pendingOffline,
    bool clearPendingOffline = false,
  }) =>
      GameState._(
        coins: coins ?? this.coins,
        topazes: topazes ?? this.topazes,
        catName: catName ?? this.catName,
        upgrades: upgrades == null ? this.upgrades : Map.unmodifiable(upgrades),
        activeBuffs: activeBuffs == null
            ? this.activeBuffs
            : Map.unmodifiable(activeBuffs),
        ownedEffects: ownedEffects == null
            ? this.ownedEffects
            : Set.unmodifiable(ownedEffects),
        selectedEffect: selectedEffect ?? this.selectedEffect,
        paletteId: paletteId ?? this.paletteId,
        themeMode: themeMode ?? this.themeMode,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        notificationPermissionAsked:
            notificationPermissionAsked ?? this.notificationPermissionAsked,
        hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
        onboardingDone: onboardingDone ?? this.onboardingDone,
        lastSeen: lastSeen ?? this.lastSeen,
        lastPushDate: lastPushDate ?? this.lastPushDate,
        totalTaps: totalTaps ?? this.totalTaps,
        notifiedLevel: notifiedLevel ?? this.notifiedLevel,
        totalCoinsEarned: totalCoinsEarned ?? this.totalCoinsEarned,
        pendingOffline:
            clearPendingOffline ? null : pendingOffline ?? this.pendingOffline,
      );

  Map<String, Object?> toJson() => {
        'version': GameConstants.saveVersion,
        'coins': coins,
        'topazes': topazes,
        'catName': catName,
        'upgrades': upgrades,
        'activeBuffs': activeBuffs.map(
            (id, endsAt) => MapEntry(id, endsAt.toUtc().toIso8601String())),
        'ownedEffects': ownedEffects.toList(),
        'selectedEffect': selectedEffect,
        'paletteId': paletteId,
        'themeMode': themeMode.name,
        'notificationsEnabled': notificationsEnabled,
        'notificationPermissionAsked': notificationPermissionAsked,
        'hapticsEnabled': hapticsEnabled,
        'onboardingDone': onboardingDone,
        'lastSeen': lastSeen.toUtc().toIso8601String(),
        'lastPushDate': lastPushDate,
        'totalTaps': totalTaps,
        'notifiedLevel': notifiedLevel,
        'totalCoinsEarned': totalCoinsEarned,
        if (pendingOffline case final reward?)
          'pendingOffline': reward.toJson(),
      };

  static int _nonNegativeInt(Object? value) =>
      value is int && value >= 0 ? value : 0;
  static double _nonNegativeDouble(Object? value) =>
      value is num && value.isFinite && value >= 0 ? value.toDouble() : 0;
  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
}
