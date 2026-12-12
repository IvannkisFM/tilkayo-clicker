import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/strings.dart';
import '../../logic/game_controller.dart';

class OnboardingDialog extends StatefulWidget {
  const OnboardingDialog({super.key});

  @override
  State<OnboardingDialog> createState() => _OnboardingDialogState();
}

class _OnboardingDialogState extends State<OnboardingDialog> {
  final _name = TextEditingController();

  void _continue() {
    context.read<GameController>().completeOnboarding(_name.text);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        child: AlertDialog(
          scrollable: true,
          icon: const CircleAvatar(radius: 24, child: Icon(Icons.pets)),
          title: const Text(AppStrings.onboardingTitle),
          content: TextField(
            controller: _name,
            maxLength: GameConstants.maxNameLength,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              floatingLabelBehavior: FloatingLabelBehavior.always,
              labelText: AppStrings.catNameLabel,
              hintText: AppStrings.catNameHint,
            ),
            onSubmitted: (_) => _continue(),
          ),
          actions: [
            FilledButton(
                onPressed: _continue,
                child: const Text(AppStrings.continueLabel))
          ],
        ),
      );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }
}
