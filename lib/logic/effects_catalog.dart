import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../data/models/tap_effect_def.dart';

const effectsCatalog = <String, TapEffectDef>{
  GameConstants.sparks: TapEffectDef(GameConstants.sparks, Icons.auto_awesome),
  GameConstants.hearts: TapEffectDef(GameConstants.hearts, Icons.favorite),
  GameConstants.bubbles:
      TapEffectDef(GameConstants.bubbles, Icons.bubble_chart),
  GameConstants.stars: TapEffectDef(GameConstants.stars, Icons.star_rounded),
};
