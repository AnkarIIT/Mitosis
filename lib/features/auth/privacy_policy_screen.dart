import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AdaptiveColors.background(context),
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
            children: [
              Text('Privacy Policy', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'Last updated: 1 November 2026',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AdaptiveColors.textSecondary(context),
                ),
              ),
              const SizedBox(height: 24),
              _PolicySection(
                title: 'Who this policy covers',
                body:
                    'This policy explains how NEET Mitos handles information when you use its Android, iOS, or web app. The app is local-first: most study activity stays on your device unless a cloud feature is enabled or you choose to use an online service.',
              ),
              _PolicySection(
                title: 'Information in the app',
                body:
                    'Depending on the features you use, the app may store your email address, username, optional name or phone number, account ID, and sign-in state. It also stores study data such as answers, quiz results, topic progress, bookmarks, flashcard reviews, goals, and reminder preferences. This information is used to provide the features you request.',
              ),
              _PolicySection(
                title: 'Where information is stored',
                body:
                    'Study history and local account records are stored in an app database on your device. That database is not encrypted by the app; use your device lock and device encryption, and avoid sharing a device profile. The optional Gemini API key is stored using the platform secure-storage facility. On the web, app preferences use browser storage. When Supabase sign-in is configured, the Supabase Flutter SDK persists its authentication session in browser localStorage; localStorage is not a cookie and is accessible to scripts running on this site. Signing out removes the Supabase session.',
              ),
              _PolicySection(
                title: 'Cloud sign-in and sync',
                body:
                    'If cloud authentication is configured and you sign in, Supabase processes your account details and authentication session. Cloud study-data sync is a separate feature and is disabled in the default build; when enabled, the app sends the supported study records to Supabase for your account. The app uses account-scoped access controls for synced user data. Supabase handles that information under its own privacy terms.',
              ),
              _PolicySection(
                title: 'AI features',
                body:
                    'When you use an AI feature, the text and study context you submit are sent to Google Gemini for a response. If you enter your own Gemini key, the request goes from your device to Google; Mitos stores that key in platform secure storage and does not send it to Mitos servers. If an app-managed AI proxy is enabled in a build, the request passes through a Supabase Edge Function before reaching Google. The proxy records a keyed pseudonymous rate-limit identifier and request time. Non-personal educational responses may be cached for up to 90 days; prompts are not stored in that cache. Google processes requests under its own terms and privacy policy.',
              ),
              _PolicySection(
                title: 'Email and account security',
                body:
                    'When you request account verification, a sign-in code, a two-factor code, or a password reset, the app sends the destination email and the required message data to our server and transactional email provider (Resend). Rate limiting uses an account identifier or a pseudonymous IP-derived identifier, a keyed recipient fingerprint, and a timestamp. These records are used to prevent abuse and are scheduled for deletion after 48 hours when the Supabase Cron job is enabled. Never send your password or one-time code to support.',
              ),
              _PolicySection(
                title: 'Cookies, analytics, and advertising',
                body:
                    'Mitos does not use advertising or analytics trackers. The Flutter web app does not set a Mitos tracking cookie. Supabase email sign-in uses browser localStorage for session persistence. See Cookies & Browser Storage for details. The Android and iOS apps do not use browser cookies for app sign-in.',
              ),
              _PolicySection(
                title: 'When information is shared',
                body:
                    'We do not sell personal information. Information is shared only with services needed for a feature you use: Supabase for configured email authentication and optional sync, Google for Gemini, and Resend for transactional email. We may also disclose information when required by law.',
              ),
              _PolicySection(
                title: 'Retention and deletion',
                body:
                    'Local information stays on your device until you clear it, clear app storage, or uninstall the app. Use Delete Account in Settings to request deletion of a signed-in account and associated cloud data; the flow clears account-specific local records. Shared offline learning content may remain on your device. If cloud deletion fails, the app reports that separately. Email rate-limit records are scheduled for deletion after 48 hours when the database cleanup job is active. AI rate-limit records are retained for up to 30 days and cached educational responses for up to 90 days when the corresponding database cleanup jobs are active. If you cannot access the in-app controls, contact support@neetmitos.app.',
              ),
              _PolicySection(
                title: 'Your choices and requests',
                body:
                    'You can use the app as a guest, choose whether to use cloud sign-in, avoid AI features, clear local progress, and request account deletion. Depending on your location, you may also have rights to access, correct, or delete personal information. Contact support@neetmitos.app and tell us what you need; do not include your password or sign-in code. We may ask for reasonable proof that a request is yours.',
              ),
              _PolicySection(
                title: 'Students under 18',
                body:
                    'NEET Mitos is an educational app and may be used by students who are minors. The app does not ask for date of birth and does not independently verify age or parental permission. If you are under 18, use the app with a parent or guardian’s permission and supervision. Parents or guardians can contact support@neetmitos.app with questions or a deletion request.',
              ),
              _PolicySection(
                title: 'Security and international processing',
                body:
                    'Network requests to our configured services use HTTPS. Data handled by Supabase, Google, and Resend may be processed in countries where those providers operate. No internet-connected service or local database can be guaranteed completely secure; keep your device and account credentials protected.',
              ),
              _PolicySection(
                title: 'Changes and contact',
                body:
                    'We may revise this policy when the app or its data practices change. We will update the date above and ask signed-in users to acknowledge a new policy version in the app when required. Questions or privacy requests: support@neetmitos.app.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String body;

  const _PolicySection({required this.title, required this.body});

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
