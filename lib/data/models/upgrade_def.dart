import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../core/strings.dart';

class UpgradeDef {
  const UpgradeDef(this.id, this.icon);

  final String id;
  final IconData icon;

  String get name => AppStrings.upgradeNames[id]!;
  int get unlockLevel => GameConstants.upgrades[id]!.$1;
  int get baseCost => GameConstants.upgrades[id]!.$2;
  double get growth => GameConstants.upgrades[id]!.$3;
  int get maxLevel => GameConstants.upgrades[id]!.$4;

  int cost(int level) => (baseCost * math.pow(growth, level)).ceil();
}
