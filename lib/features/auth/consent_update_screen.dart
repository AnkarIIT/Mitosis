import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/tables/consent_records_table.dart';
import '../../core/providers/auth_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// Shown when the signed-in user has not accepted the current version of the
/// terms/privacy documents (i.e. a version was bumped after they signed up).
///
/// The router gates all non-public routes on this screen, so study stays
/// blocked until the updated documents are accepted — which is what the
/// privacy policy promises and what makes the versioned consent rows meaningful.
class ConsentUpdateScreen extends ConsumerWidget {
  const ConsentUpdateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AdaptiveColors.surfaceWarm(context),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 48,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Our policies have been updated',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'We have updated our Terms of Use and Privacy Policy '
                    '(version ${ConsentDocument.termsVersion}). Please review '
                    'and accept them to continue studying.',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  _DocumentLink(
                    label: 'Read the Terms of Use',
                    version: ConsentDocument.termsVersion,
                    onTap: () => context.push('/terms'),
                  ),
                  const SizedBox(height: 8),
                  _DocumentLink(
                    label: 'Read the Privacy Policy',
                    version: ConsentDocument.privacyVersion,
                    onTap: () => context.push('/privacy'),
                  ),
                  const SizedBox(height: 28),
                  FilledButton(
                    onPressed: () async {
                      await ref
                          .read(authProvider.notifier)
                          .acceptUpdatedConsent();
                      // Clearing the flag re-runs the router redirect, which
                      // returns to the route the user was originally heading
                      // for; this explicit go covers the cold-start case.
                      if (context.mounted) context.go('/');
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: const Text('I Agree — Continue'),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Your previous consent covered an older version of these '
                    'documents. Nothing about your study data changes.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AdaptiveColors.textSecondary(context),
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DocumentLink extends StatelessWidget {
  const _DocumentLink({
    required this.label,
    required this.version,
    required this.onTap,
  });

  final String label;
  final String version;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: AdaptiveColors.divider(context).withValues(alpha: 0.5),
        ),
      ),
      child: ListTile(
        leading: Icon(
          Icons.description_outlined,
          color: AppColors.primary,
        ),
        title: Text(label),
        subtitle: Text('Version $version'),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
