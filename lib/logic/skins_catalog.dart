import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/strings.dart';

/// Редкости скинов и их цвета: рыжий, зелёный, фиолетовый, мятный, праздничный.
abstract final class SkinRarity {
  static const colors = <String, Color>{
    GameConstants.skinCommon: Color(0xffe08a3c),
    GameConstants.skinUncommon: Color(0xff4caf6d),
    GameConstants.skinEpic: Color(0xff9b59d0),
    GameConstants.skinLegendary: Color(0xff3ecfa4),
    GameConstants.skinEvent: Color(0xffe05a5a),
  };

  /// Рождественский: мягко-красный с белым по диагонали.
  static const eventGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xffe05a5a), Color(0xfffff6f4)],
  );

  static Color color(String rarity) =>
      colors[rarity] ?? colors[GameConstants.skinCommon]!;

  static String name(String rarity) => AppStrings.rarityNames[rarity]!;

  static bool isEvent(String rarity) => rarity == GameConstants.skinEvent;
}

class SkinDef {
  const SkinDef(this.id);

  final String id;

  String get name => AppStrings.skinNames[id]!;
  String get asset => GameConstants.skins[id]!.$1;
  String get rarity => GameConstants.skins[id]!.$2;
  bool get rollable => GameConstants.skins[id]!.$3;
  bool get isEvent => SkinRarity.isEvent(rarity);
  Color get color => SkinRarity.color(rarity);
  String get rarityName => SkinRarity.name(rarity);
}

final skinsCatalog = <String, SkinDef>{
  for (final id in GameConstants.skins.keys) id: SkinDef(id),
};
