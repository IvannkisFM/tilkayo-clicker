import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../core/strings.dart';

class TapEffectDef {
  const TapEffectDef(this.id, this.icon);

  final String id;
  final IconData icon;

  String get name => AppStrings.effectNames[id]!;
  int get price => GameConstants.effects[id]!.price;
  bool get inTopazes => GameConstants.effects[id]!.inTopazes;
}
