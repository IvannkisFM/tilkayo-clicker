import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/constants.dart';
import '../../core/strings.dart';
import '../../logic/game_controller.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settings)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const _CatNameSettings(),
            const SizedBox(height: 24),
            const _ThemeSettings(),
            const SizedBox(height: 24),
            const Card.filled(
                child:
                    Column(children: [_NotificationSwitch(), _HapticSwitch()])),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => _confirmReset(context),
                style: TextButton.styleFrom(foregroundColor: colors.error),
                child: const Text(AppStrings.resetTitle),
              ),
            ),
            const SizedBox(height: 24),
            Text(AppStrings.aboutTitle,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text(AppStrings.version),
            const SizedBox(height: 4),
            const Text(AppStrings.aboutBody),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text(AppStrings.resetTitle),
        content: const Text(AppStrings.resetBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(AppStrings.cancel)),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            child: const Text(AppStrings.resetConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<GameController>().resetProgress();
    if (context.mounted) Navigator.of(context).pop();
  }
}

class _CatNameSettings extends StatefulWidget {
  const _CatNameSettings();

  @override
  State<_CatNameSettings> createState() => _CatNameSettingsState();
}

class _CatNameSettingsState extends State<_CatNameSettings> {
  late final _name =
      TextEditingController(text: context.read<GameController>().catName);

  void _saveName() {
    final game = context.read<GameController>();
    game.setName(_name.text);
    _name.text = game.catName;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text(AppStrings.nameSaved)));
  }

  @override
  Widget build(BuildContext context) => Card.filled(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _name,
                maxLength: GameConstants.maxNameLength,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: AppStrings.catNameLabel,
                  hintText: AppStrings.catNameHint,
                ),
                onSubmitted: (_) => _saveName(),
              ),
              FilledButton.tonal(
                  onPressed: _saveName, child: const Text(AppStrings.save)),
            ],
          ),
        ),
      );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }
}

class _ThemeSettings extends StatelessWidget {
  const _ThemeSettings();

  static const _themeModes = {
    ThemeMode.light: AppStrings.themeLight,
    ThemeMode.dark: AppStrings.themeDark,
    ThemeMode.system: AppStrings.themeSystem,
  };

  @override
  Widget build(BuildContext context) {
    final status = context
        .select((GameController game) => (game.paletteId, game.themeMode));
    final theme = Theme.of(context);
    final game = context.read<GameController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.themeTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(AppStrings.paletteNames[status.$1]!,
            style: theme.textTheme.bodySmall),
        const SizedBox(height: 4),
        Wrap(
          spacing: 3,
          runSpacing: 4,
          children: [
            for (final palette in GameConstants.paletteSeeds.keys)
              _PaletteSwatch(
                  id: palette,
                  selected: status.$1 == palette,
                  onTap: () => game.setPalette(palette)),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 4, children: [
          for (final entry in _themeModes.entries)
            ChoiceChip(
              label: Text(entry.value),
              selected: status.$2 == entry.key,
              materialTapTargetSize: MaterialTapTargetSize.padded,
              onSelected: (_) => game.setThemeMode(entry.key),
            ),
        ]),
      ],
    );
  }
}

class _PaletteSwatch extends StatelessWidget {
  const _PaletteSwatch(
      {required this.id, required this.selected, required this.onTap});

  final String id;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppTheme.colors(id, theme.brightness);
    return Semantics(
      label: AppStrings.paletteNames[id],
      button: true,
      selected: selected,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(
          dimension: GameConstants.minAppHitSize,
          child: Center(
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: ShapeDecoration(
                  shape: CircleBorder(
                side: selected
                    ? BorderSide(color: theme.colorScheme.outline, width: 3)
                    : BorderSide.none,
              )),
              child: CircleAvatar(
                radius: 22,
                backgroundColor: palette.primary,
                foregroundColor: palette.onPrimary,
                child:
                    selected ? const Icon(Icons.check_rounded, size: 20) : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationSwitch extends StatefulWidget {
  const _NotificationSwitch();

  @override
  State<_NotificationSwitch> createState() => _NotificationSwitchState();
}

class _NotificationSwitchState extends State<_NotificationSwitch> {
  bool _busy = false;

  Future<void> _toggle(bool value) async {
    setState(() => _busy = true);
    final game = context.read<GameController>();
    try {
      if (value && await game.shouldExplainNotificationPermission()) {
        if (!mounted) return;
        final agreed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            scrollable: true,
            title: const Text(AppStrings.notificationsTitle),
            content: const Text(AppStrings.notificationsExplanation),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text(AppStrings.cancel)),
              FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text(AppStrings.continueLabel)),
            ],
          ),
        );
        if (agreed != true || !mounted) return;
      }
      final changed = await game.setNotificationsEnabled(value);
      if (mounted && !changed) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(AppStrings.notificationsDisabled)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => SwitchListTile(
        secondary: const Icon(Icons.notifications_outlined),
        title: const Text(AppStrings.notificationsTitle),
        value:
            context.select((GameController game) => game.notificationsEnabled),
        onChanged: _busy ? null : _toggle,
      );
}

class _HapticSwitch extends StatelessWidget {
  const _HapticSwitch();

  @override
  Widget build(BuildContext context) => SwitchListTile(
        secondary: const Icon(Icons.vibration),
        title: const Text(AppStrings.hapticsTitle),
        value: context.select((GameController game) => game.hapticsEnabled),
        onChanged: context.read<GameController>().setHapticsEnabled,
      );
}
