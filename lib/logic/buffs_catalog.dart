import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../data/models/buff_def.dart';

const buffsCatalog = <String, BuffDef>{
  GameConstants.goldenPaw: BuffDef(GameConstants.goldenPaw, Icons.pets),
  GameConstants.purrStorm: BuffDef(GameConstants.purrStorm, Icons.air),
  GameConstants.luckyWhisker: BuffDef(GameConstants.luckyWhisker, Icons.bolt),
};
