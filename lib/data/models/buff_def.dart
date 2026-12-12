import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../core/strings.dart';

class BuffDef {
  const BuffDef(this.id, this.icon);

  final String id;
  final IconData icon;

  String get name => AppStrings.buffNames[id]!;
  String get description => AppStrings.buffDescriptions[id]!;
  int get price => GameConstants.buffs[id]!.$1;
  Duration get duration => GameConstants.buffs[id]!.$2;
  bool get isInstant => duration == Duration.zero;
}
