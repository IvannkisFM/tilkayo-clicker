import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'core/strings.dart';
import 'logic/game_controller.dart';
import 'ui/home_screen.dart';

class TiltapApp extends StatelessWidget {
  const TiltapApp({super.key, this.onImageReady});

  final VoidCallback? onImageReady;

  @override
  Widget build(BuildContext context) {
    final appearance = context
        .select((GameController game) => (game.paletteId, game.themeMode));
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppStrings.appName,
      locale: const Locale('ru'),
      supportedLocales: const [Locale('ru')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.build(appearance.$1, Brightness.light),
      darkTheme: AppTheme.build(appearance.$1, Brightness.dark),
      themeMode: appearance.$2,
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent,
            statusBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
            systemNavigationBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
          ),
          child: child!,
        );
      },
      home: HomeScreen(onImageReady: onImageReady),
    );
  }
}
