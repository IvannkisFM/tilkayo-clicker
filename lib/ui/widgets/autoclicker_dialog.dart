import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/strings.dart';
import '../../logic/game_controller.dart';

class AutoclickerDialog extends StatelessWidget {
  const AutoclickerDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final seconds =
        context.select((GameController game) => game.autoclickerSecondsLeft);
    final theme = Theme.of(context);
    return PopScope(
      canPop: false,
      child: AlertDialog(
        scrollable: true,
        icon: const CircleAvatar(radius: 24, child: Icon(Icons.pets)),
        title: const Text(AppStrings.autoclickerTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppStrings.autoclickerBody,
                textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            const Text(AppStrings.autoclickerHint, textAlign: TextAlign.center),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: seconds > 0
                ? null
                : () {
                    if (context.read<GameController>().dismissAutoclicker()) {
                      Navigator.of(context).pop();
                    }
                  },
            child: Text(seconds > 0
                ? AppStrings.autoclickerWait(seconds)
                : AppStrings.autoclickerRelease),
          )
        ],
      ),
    );
  }
}
