import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/repositories/save_repository.dart';
import 'logic/game_controller.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final notifications = NotificationService();
  final preferencesFuture = SharedPreferences.getInstance();
  await notifications.initialize();
  final saves = SaveRepository(await preferencesFuture);

  binding.deferFirstFrame();
  runApp(ChangeNotifierProvider(
    create: (_) => GameController(saves: saves, notifications: notifications),
    child: TiltapApp(onImageReady: binding.allowFirstFrame),
  ));
}
