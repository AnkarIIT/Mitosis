import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';

class CookiesStorageScreen extends StatelessWidget {
  const CookiesStorageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AdaptiveColors.background(context),
      appBar: AppBar(title: const Text('Cookies & Browser Storage')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
            children: [
              Text(
                'Cookies & Browser Storage',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                'NEET Mitos does not use advertising, analytics, or cross-site tracking cookies.',
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              _StorageSection(
                title: 'Sign-in on the web',
                body:
                    'When Supabase sign-in is configured, the Flutter app stores the session in this site’s browser localStorage. It is not a cookie, and scripts running on this site can access it. Signing out clears the session. Keep your browser and device profile private.',
              ),
              _StorageSection(
                title: 'App preferences',
                body:
                    'The web app may use browser storage to remember app preferences and local study data. Clearing this site’s browser data can remove locally saved information and sign you out.',
              ),
              _StorageSection(
                title: 'Mobile apps',
                body:
                    'The Android and iOS apps do not use browser cookies for app sign-in. Their local data and secure storage are described in the Privacy Policy.',
              ),
              _StorageSection(
                title: 'Manage browser data',
                body:
                    'You can remove Mitos browser data using your browser’s site-data controls. This may sign you out and delete local-only study data. Read the Privacy Policy before clearing storage if you need to keep that data.',
              ),
              TextButton.icon(
                onPressed: () => context.push('/privacy'),
                icon: const Icon(Icons.policy_outlined),
                label: const Text('Read Privacy Policy'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StorageSection extends StatelessWidget {
  const _StorageSection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(
          body,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AdaptiveColors.textSecondary(context),
            height: 1.55,
          ),
        ),
      ],
    ),
  );
}
