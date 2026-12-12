import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../data/models/upgrade_def.dart';

const upgradesCatalog = <String, UpgradeDef>{
  GameConstants.tapPower: UpgradeDef(GameConstants.tapPower, Icons.front_hand),
  GameConstants.critClaw: UpgradeDef(GameConstants.critClaw, Icons.bolt),
  GameConstants.autoPaw: UpgradeDef(GameConstants.autoPaw, Icons.pets),
  GameConstants.coinCollar:
      UpgradeDef(GameConstants.coinCollar, Icons.workspace_premium),
  GameConstants.warmBlanket: UpgradeDef(GameConstants.warmBlanket, Icons.bed),
  GameConstants.purrMult: UpgradeDef(GameConstants.purrMult, Icons.graphic_eq),
  GameConstants.sharpClaw: UpgradeDef(GameConstants.sharpClaw, Icons.hardware),
  GameConstants.cozyBed: UpgradeDef(GameConstants.cozyBed, Icons.king_bed),
  GameConstants.buffClock: UpgradeDef(GameConstants.buffClock, Icons.schedule),
  GameConstants.legendaryPurr:
      UpgradeDef(GameConstants.legendaryPurr, Icons.auto_awesome),
};
