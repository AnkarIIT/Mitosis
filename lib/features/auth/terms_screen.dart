import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AdaptiveColors.background(context),
      appBar: AppBar(title: const Text('Terms of Service')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
            children: [
              Text('Terms of Service', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'Last updated: 1 November 2026',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AdaptiveColors.textSecondary(context),
                ),
              ),
              const SizedBox(height: 24),
              _TermsSection(
                title: 'Using NEET Mitos',
                body:
                    'These terms apply when you use NEET Mitos on Android, iOS, or the web. By creating an account, you confirm that you have read and accept these terms and the Privacy Policy. You may also use supported features as a guest.',
              ),
              _TermsSection(
                title: 'Educational service',
                body:
                    'Mitos provides study planning, notes and learning resources, practice questions, mock tests, revision tools, and optional AI assistance for NEET preparation. The app is an independent study aid; it is not affiliated with or endorsed by NTA, NCERT, or a coaching provider. It does not guarantee exam results, admission, or that every item reflects the latest official syllabus.',
              ),
              _TermsSection(
                title: 'Accounts and device data',
                body:
                    'Keep your sign-in credentials private and tell us promptly if you think someone else has accessed your account. Study data is stored on your device by default. Cloud sign-in and data sync are separate capabilities and may not be available in every build. You are responsible for keeping a device backup if you need to preserve local-only data.',
              ),
              _TermsSection(
                title: 'Your use of the app',
                body:
                    'Use the app lawfully and for personal study. Do not attempt to access another person’s account or data, interfere with the service, bypass usage limits, distribute malware, or use automated means to abuse AI, email, or other services. Do not upload content you do not have the right to use.',
              ),
              _TermsSection(
                title: 'AI and third-party services',
                body:
                    'AI responses may be incomplete or incorrect and should be checked against reliable study material. When you use AI, the text you submit is processed by Google Gemini through an app-managed proxy when that feature is enabled in a build; the app accepts no personal API keys. Google, Supabase, and our transactional email provider operate under their own terms and privacy notices.',
              ),
              _TermsSection(
                title: 'Content and intellectual property',
                body:
                    'You may use Mitos content for your personal, non-commercial study. Do not republish, sell, or redistribute app content without permission from the rights holder. Content supplied by third parties remains subject to their rights and terms. You keep any rights you already hold in information you submit.',
              ),
              _TermsSection(
                title: 'Students under 18',
                body:
                    'The app is intended for students aged 13 and over. If you are under 18, you must have permission and supervision from a parent or guardian. The app does not collect your date of birth or independently verify age or guardian permission; a parent or guardian should review the Privacy Policy before you create an account.',
              ),
              _TermsSection(
                title: 'Availability, fees, and changes',
                body:
                    'The app is currently offered without charge. Features may change, be unavailable offline, or be removed as we maintain the service. If paid features are introduced, pricing and applicable terms will be shown before purchase. We may suspend access when necessary to protect users or the service, including for a serious breach of these terms.',
              ),
              _TermsSection(
                title: 'Disclaimer and liability',
                body:
                    'The app is provided as available, without a promise that it will always be uninterrupted or error-free. To the extent permitted by applicable law, Mitos is not liable for indirect or consequential loss arising from use of the app. Nothing in these terms limits a right or remedy that cannot legally be excluded.',
              ),
              _TermsSection(
                title: 'Account deletion and termination',
                body:
                    'You can stop using the app at any time. Signed-in users can request account deletion from Settings. Local-only guest data can be cleared in Settings or by clearing app storage. We may restrict or end access if you materially misuse the app or compromise its security.',
              ),
              _TermsSection(
                title: 'Governing law and contact',
                body:
                    'These terms are governed by the laws of India, subject to mandatory consumer protections that apply to you. For questions about these terms, contact support@neetmitos.app. Do not send us your password or one-time sign-in code.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TermsSection extends StatelessWidget {
  final String title;
  final String body;

  const _TermsSection({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AdaptiveColors.textSecondary(context),
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
