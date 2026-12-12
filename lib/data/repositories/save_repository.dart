import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants.dart';
import '../models/game_state.dart';

class SaveRepository {
  SaveRepository(this._preferences);

  final SharedPreferences _preferences;
  Future<void> _lastWrite = Future.value();

  GameState load(DateTime now) {
    final raw = _preferences.get(GameConstants.saveKey);
    if (raw is String) {
      try {
        final json = jsonDecode(raw);
        if (json is Map<String, dynamic>) return GameState.fromJson(json, now);
      } on FormatException {
        return GameState.fresh(now);
      }
    }
    return GameState.fresh(now);
  }

  Future<void> save(GameState state) {
    final snapshot = jsonEncode(state.toJson());
    final write = _lastWrite.then((_) async {
      if (!await _preferences.setString(GameConstants.saveKey, snapshot)) {
        throw Exception('Could not save ${GameConstants.saveKey}');
      }
    });
    _lastWrite =
        write.then<void>((_) {}, onError: (Object _, StackTrace __) {});
    return write;
  }
}
