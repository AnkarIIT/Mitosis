import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class KeyboardShortcutsScreen extends StatelessWidget {
  const KeyboardShortcutsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AdaptiveColors.background(context),
    appBar: AppBar(title: const Text('Keyboard shortcuts')),
    body: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Move around Mitos faster',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Use these shortcuts on a physical keyboard. They work while the main app is open and do not replace normal keyboard navigation.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AdaptiveColors.textSecondary(context),
              ),
            ),
            const SizedBox(height: 24),
            const _ShortcutRow(keys: 'Alt + 1', action: 'Open Today'),
            const _ShortcutRow(keys: 'Alt + 2', action: 'Open Study'),
            const _ShortcutRow(keys: 'Alt + 3', action: 'Open Tests'),
            const _ShortcutRow(keys: 'Alt + 4', action: 'Open You'),
          ],
        ),
      ),
    ),
  );
}

class _ShortcutRow extends StatelessWidget {
  const _ShortcutRow({required this.keys, required this.action});
  final String keys;
  final String action;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      title: Text(action),
      trailing: DecoratedBox(
        decoration: BoxDecoration(
          color: AdaptiveColors.primaryContainer(context),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(keys, style: Theme.of(context).textTheme.labelLarge),
        ),
      ),
    ),
  );
}
