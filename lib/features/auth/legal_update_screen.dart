import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/tables/consent_records_table.dart';
import '../../core/providers/providers.dart';
import '../../core/theme/app_theme.dart';

class LegalUpdateScreen extends ConsumerStatefulWidget {
  const LegalUpdateScreen({super.key});

  @override
  ConsumerState<LegalUpdateScreen> createState() => _LegalUpdateScreenState();
}

class _LegalUpdateScreenState extends ConsumerState<LegalUpdateScreen> {
  bool _termsAccepted = false;
  bool _privacyAccepted = false;
  bool _saving = false;

  Future<void> _continue() async {
    final user = ref.read(authProvider).user;
    if (user == null || !_termsAccepted || !_privacyAccepted) return;
    setState(() => _saving = true);
    final database = ref.read(databaseProvider);
    try {
      await database.recordConsent(
        user.id,
        document: ConsentDocument.terms,
        version: ConsentDocument.termsVersion,
      );
      await database.recordConsent(
        user.id,
        document: ConsentDocument.privacy,
        version: ConsentDocument.privacyVersion,
      );
      if (!mounted) return;
      context.go('/');
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save your choice. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AdaptiveColors.background(context),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(24),
            shrinkWrap: true,
            children: [
              Icon(Icons.policy_outlined, size: 40, color: AdaptiveColors.primary(context)),
              const SizedBox(height: 20),
              Text(
                'Please review the updated policies',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'We updated our Privacy Policy and Terms of Service. Review both before continuing to your account.',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AdaptiveColors.textSecondary(context)),
              ),
              const SizedBox(height: 20),
              CheckboxListTile(
                value: _termsAccepted,
                onChanged: (value) => setState(() => _termsAccepted = value ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: Wrap(
                  children: [
                    const Text('I agree to the '),
                    TextButton(
                      onPressed: () => context.push('/terms'),
                      child: const Text('Terms of Service'),
                    ),
                  ],
                ),
              ),
              CheckboxListTile(
                value: _privacyAccepted,
                onChanged: (value) => setState(() => _privacyAccepted = value ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: Wrap(
                  children: [
                    const Text('I acknowledge the '),
                    TextButton(
                      onPressed: () => context.push('/privacy'),
                      child: const Text('Privacy Policy'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _termsAccepted && _privacyAccepted && !_saving ? _continue : null,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Continue'),
              ),
              TextButton(
                onPressed: _saving ? null : () => ref.read(authProvider.notifier).logout(),
                child: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
