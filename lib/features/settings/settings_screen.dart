import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/providers.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/feature_flags.dart';
import '../../core/services/auth_service.dart' show kGooglePasswordSentinel;

import '../../core/services/biometric_service.dart';

import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _remindersEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);
  bool _biometricEnabled = false;
  bool _isImportingPyqs = false;
  BiometricStatus _biometricStatus = BiometricStatus.unavailable;
  String? _biometricUnavailableReason;

  @override
  void initState() {
    super.initState();
    _loadNotificationSettings();
    _loadBiometricSettings();
  }

  Future<void> _loadNotificationSettings() async {
    final service = ref.read(notificationServiceProvider);
    final enabled = await service.areRemindersEnabled();
    final timeStr = await service.getReminderTime();
    final parts = timeStr.split(':');
    final hour = parts.isNotEmpty ? int.tryParse(parts[0]) : null;
    final minute = parts.length > 1 ? int.tryParse(parts[1]) : null;
    if (!mounted) return;
    setState(() {
      _remindersEnabled = enabled;
      if (hour != null &&
          minute != null &&
          hour >= 0 &&
          hour < 24 &&
          minute >= 0 &&
          minute < 60) {
        _reminderTime = TimeOfDay(hour: hour, minute: minute);
      }
    });
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null && picked != _reminderTime) {
      setState(() {
        _reminderTime = picked;
      });
      if (_remindersEnabled) {
        await ref
            .read(notificationServiceProvider)
            .scheduleDailyReminder(hour: picked.hour, minute: picked.minute);
      }
    }
  }

  Future<void> _toggleReminders(bool value) async {
    final service = ref.read(notificationServiceProvider);
    if (value) {
      final granted = await service.requestPermissions();
      if (granted) {
        await service.scheduleDailyReminder(
          hour: _reminderTime.hour,
          minute: _reminderTime.minute,
        );
        setState(() => _remindersEnabled = true);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Notification permissions are required for reminders.',
              ),
            ),
          );
        }
      }
    } else {
      await service.cancelAllReminders();
      setState(() => _remindersEnabled = false);
    }
  }

  Future<void> _loadBiometricSettings() async {
    final service = ref.read(biometricServiceProvider);
    final status = await service.getBiometricStatus();
    final enabled = await service.isBiometricEnabled();

    String? reason;
    switch (status) {
      case BiometricStatus.available:
        reason = null;
        break;
      case BiometricStatus.enrolledButUnavailable:
        reason =
            'No fingerprint or face enrolled. Add one in device Settings to enable app lock.';
        break;
      case BiometricStatus.unavailable:
        reason = 'This device does not support biometric authentication.';
        break;
      case BiometricStatus.error:
        reason = 'Could not check biometric availability. Please try again.';
        break;
    }

    if (mounted) {
      setState(() {
        _biometricStatus = status;
        _biometricUnavailableReason = reason;
        _biometricEnabled = enabled;
      });
    }
  }

  Future<void> _toggleBiometric(bool value) async {
    final service = ref.read(biometricServiceProvider);
    if (value) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          icon: Icon(
            Icons.fingerprint,
            size: 32,
            color: AdaptiveColors.primary(context),
          ),
          title: const Text('Enable Biometric Lock?'),
          content: const Text(
            'You will need to authenticate with your fingerprint, face, or device PIN every time you open the app.',
          ),
          actions: [
            TextButton(
              onPressed: () => context.pop(false),
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: () => context.pop(true),
              child: const Text('ENABLE'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;

      final success = await service.authenticate();
      if (success) {
        await service.setBiometricEnabled(true);
        if (mounted) {
          setState(() => _biometricEnabled = true);
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Authentication failed. Lock not enabled.'),
          ),
        );
      }
    } else {
      await service.setBiometricEnabled(false);
      if (mounted) {
        setState(() => _biometricEnabled = false);
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out?'),
        content: const Text(
          'Your local progress stays on this device. You can sign back in anytime.',
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => context.pop(true),
            child: const Text('SIGN OUT'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authProvider.notifier).logout();
    }
  }

  void _showBackupInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.backup_outlined, size: 32),
        title: const Text('Backup Data'),
        content: const Text(
          'Your quiz progress, flashcard schedules, and error book are stored locally on this device.\n\n'
          'A future update will add cloud backup for signed-in users. For now, your data stays safe on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showCloudConfigDialog() {
    final urlController = TextEditingController(text: AppConfig.supabaseUrl);
    final keyController = TextEditingController(
      text: AppConfig.supabaseAnonKey,
    );
    final formKey = GlobalKey<FormState>();
    bool isLoading = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          icon: Icon(
            AppConfig.isCloudAuthConfigured
                ? Icons.cloud_done
                : Icons.cloud_off,
            size: 32,
            color: AppConfig.isCloudAuthConfigured
                ? Colors.green
                : AdaptiveColors.textSecondary(context),
          ),
          title: const Text('Cloud Configuration'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enter your Supabase credentials to enable email sign-in and optional cloud sync.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AdaptiveColors.textSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: urlController,
                    decoration: const InputDecoration(
                      labelText: 'Supabase Project URL',
                      hintText: 'https://xxx.supabase.co',
                      prefixIcon: Icon(Icons.link),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter your Supabase URL';
                      }
                      if (!value.trim().startsWith('https://') ||
                          !value.trim().endsWith('.supabase.co')) {
                        return 'Must be a valid Supabase URL';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: keyController,
                    decoration: const InputDecoration(
                      labelText: 'Supabase Anon/Public Key',
                      hintText: 'eyJhbGciOiJIUzI1NiIs...',
                      prefixIcon: Icon(Icons.key),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter your anon key';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AdaptiveColors.primaryContainer(context),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 18,
                          color: AdaptiveColors.primary(context),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Find these in Supabase Dashboard → Settings → API.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AdaptiveColors.onPrimaryContainer(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
            if (AppConfig.isLocalConfigConfigured)
              TextButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        await AppConfig.clearLocalConfig();
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Local config cleared. Restart app to apply.',
                              ),
                            ),
                          );
                        }
                      },
                child: const Text('CLEAR CONFIG'),
              ),
            FilledButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => isLoading = true);
                      await AppConfig.saveLocalConfig(
                        supabaseUrl: urlController.text.trim(),
                        supabaseAnonKey: keyController.text.trim(),
                      );
                      setDialogState(() => isLoading = false);
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Cloud config saved! Restart app to connect.',
                          ),
                        ),
                      );
                    },
              child: isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('SAVE & RESTART'),
            ),
          ],
        ),
      ),
    );
  }

  void _showRestoreInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.restore_outlined, size: 32),
        title: const Text('Restore Data'),
        content: const Text(
          'Data restore will be available in a future update when cloud backup is launched.\n\n'
          'Your current data is preserved as long as you don\'t uninstall the app.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Opens the published Privacy Policy.
  ///
  /// Previously this showed a self-declared placeholder dialog that directly
  /// contradicted the shipped policy: it claimed "We do not collect, sell, or
  /// share any personal data" while the app emails OTP codes off-device, and it
  /// labelled itself "a placeholder policy" even though a full twelve-section
  /// policy existed at /privacy — reachable only from the signup checkbox. The
  /// About section wired this method, so the real policy was unreachable from
  /// Settings and the contradictory copy was what shipped.
  void _showPrivacyPolicy() {
    context.push('/privacy');
  }

  void _showTerms() {
    context.push('/terms');
  }

  void _showHelp() {
    context.push('/help');
  }

  void _showResetConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset All Progress?'),
        content: const Text(
          'This will permanently delete your quiz history and topic progress. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              await ref.read(userProgressProvider.notifier).clearAllProgress();
              if (!context.mounted) return;
              context.pop();
              messenger.showSnackBar(
                const SnackBar(content: Text('Progress has been reset.')),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: AdaptiveColors.error(context),
            ),
            child: const Text('RESET'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountConfirmation() {
    // Re-authentication before an irreversible action: password accounts must
    // re-enter their password; federated/guest accounts type DELETE. The
    // Edge Function's own contract says the UI owns this check.
    final user = ref.read(authProvider).user;
    final hasLocalPassword = user != null &&
        user.passwordHash != null &&
        user.passwordHash!.isNotEmpty &&
        user.passwordHash != kGooglePasswordSentinel;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _DeleteAccountDialog(
        hasLocalPassword: hasLocalPassword,
        onDelete: (password) =>
            ref.read(authProvider.notifier).deleteAccountReauth(password),
      ),
    );
  }

  Future<void> _downloadPyqs() async {
    final messenger = ScaffoldMessenger.of(context);
    final downloader = ref.read(pyqDownloaderProvider);

    messenger.showSnackBar(
      const SnackBar(
        content: Text('Downloading NEET PYQs... This may take a while.'),
        duration: Duration(seconds: 2),
      ),
    );

    try {
      final count = await downloader.downloadAll();
      if (!mounted) return;

      if (count > 0) {
        messenger.showSnackBar(
          SnackBar(
            content: Text('Successfully downloaded $count NEET PYQ questions!'),
            backgroundColor: AdaptiveColors.success(context),
          ),
        );
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: const Text(
              'No new questions downloaded. Sources may be unavailable.',
            ),
            backgroundColor: AdaptiveColors.warning(context),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Download failed: $e'),
          backgroundColor: AdaptiveColors.error(context),
        ),
      );
    }
  }

  Future<void> _importOfficialPyqs() async {
    final messenger = ScaffoldMessenger.of(context);
    final service = ref.read(pyqImportServiceProvider);

    setState(() => _isImportingPyqs = true);
    try {
      final result = await service.importFromAsset();
      if (!mounted) return;
      ref.invalidate(allQuestionsProvider);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            result.inserted > 0
                ? 'Imported ${result.inserted} PYQ questions!'
                : result.skippedNoKey > 0
                ? 'No questions imported yet: the PYQ bank has no answer keys '
                      '(${result.skippedNoKey} skipped). Official keys are needed first.'
                : 'No new PYQ questions to import.',
          ),
          backgroundColor: result.inserted > 0
              ? AdaptiveColors.success(context)
              : AdaptiveColors.warning(context),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('PYQ import failed: $e'),
          backgroundColor: AdaptiveColors.error(context),
        ),
      );
    } finally {
      if (mounted) setState(() => _isImportingPyqs = false);
    }
  }

  Future<void> _showEnable2FADialog() async {
    final authStateLocal = ref.read(authProvider);
    final emailController = TextEditingController(
      text: authStateLocal.user?.email ?? '',
    );
    final codeController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool codeSent = false;
    bool isLoading = false;

    if (!mounted) return;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            codeSent
                ? 'Enter verification code'
                : 'Enable Two-Factor Authentication',
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!codeSent)
                  TextFormField(
                    controller: emailController,
                    enabled: false,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  )
                else
                  TextFormField(
                    controller: codeController,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    maxLength: 6,
                    decoration: const InputDecoration(
                      labelText: 'Verification Code',
                      prefixIcon: Icon(Icons.pin_outlined),
                      helperText: 'Check your email for the 6-digit code',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length != 6) {
                        return 'Enter the 6-digit code';
                      }
                      return null;
                    },
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      if (!codeSent) {
                        if (emailController.text.trim().isEmpty) return;
                        setDialogState(() => isLoading = true);
                        final success = await ref
                            .read(authProvider.notifier)
                            .enable2FA(emailController.text.trim());
                        setDialogState(() {
                          isLoading = false;
                          codeSent = success;
                        });
                        if (!context.mounted) return;
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Verification code sent to your email.',
                              ),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ref.read(authProvider).error ??
                                    'Could not enable 2FA.',
                              ),
                            ),
                          );
                          Navigator.pop(context);
                        }
                      } else {
                        if (!formKey.currentState!.validate()) return;
                        setDialogState(() => isLoading = true);
                        final success = await ref
                            .read(authProvider.notifier)
                            .confirmEnable2FA(
                              emailController.text.trim(),
                              codeController.text.trim(),
                            );
                        setDialogState(() => isLoading = false);
                        if (!context.mounted) return;
                        if (success) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Two-factor authentication enabled.',
                              ),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ref.read(authProvider).error ??
                                    'Invalid or expired code.',
                              ),
                            ),
                          );
                        }
                      }
                    },
              child: isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(codeSent ? 'VERIFY' : 'SEND CODE'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), elevation: 0),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader('Account'),
          _buildSettingsCard([
            ListTile(
              leading: CircleAvatar(
                backgroundColor: AdaptiveColors.primaryContainer(context),
                child: Icon(
                  Icons.person,
                  color: AdaptiveColors.primary(context),
                ),
              ),
              title: Text(authState.user?.username ?? 'Guest User'),
              subtitle: Text(
                authState.user?.email ?? 'Sign in to sync progress',
              ),
              trailing: TextButton(
                onPressed: () {
                  context.push('/profile');
                },
                child: const Text('EDIT'),
              ),
            ),
            const Divider(height: 1),
            SwitchListTile(
              title: const Text('Two-Factor Authentication'),
              subtitle: const Text('Extra security via Email OTP'),
              value: authState.user?.isTwoFactorEnabled ?? false,
              onChanged: authState.user == null
                  ? null
                  : (value) async {
                      if (value) {
                        await _showEnable2FADialog();
                      } else {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text(
                              'Disable Two-Factor Authentication?',
                            ),
                            content: const Text(
                              'Your account will be less secure without 2FA.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('CANCEL'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('DISABLE'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) {
                          await ref.read(authProvider.notifier).disable2FA();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Two-factor authentication disabled.',
                                ),
                              ),
                            );
                          }
                        }
                      }
                    },
              secondary: const Icon(Icons.security),
            ),
          ]),
          const SizedBox(height: 24),

          _buildSectionHeader('Cloud Configuration'),
          _buildSettingsCard([
            ListTile(
              leading: Icon(
                AppConfig.isCloudAuthConfigured
                    ? Icons.cloud_done
                    : Icons.cloud_off,
                color: AppConfig.isCloudAuthConfigured
                    ? Colors.green
                    : AdaptiveColors.textSecondary(context),
              ),
              title: const Text('Email Sign-In & Cloud Sync'),
              subtitle: Text(AppConfig.cloudAuthHelpText),
              trailing: Icon(
                AppConfig.isCloudAuthConfigured
                    ? Icons.check_circle
                    : Icons.settings,
                color: AppConfig.isCloudAuthConfigured
                    ? Colors.green
                    : AdaptiveColors.primary(context),
              ),
              onTap: _showCloudConfigDialog,
            ),
          ]),
          const SizedBox(height: 24),

          _buildSectionHeader('Appearance'),
          _buildSettingsCard([
            SwitchListTile(
              title: const Text('Dark Mode'),
              subtitle: const Text('Reduces eye strain at night'),
              value: themeMode == ThemeMode.dark,
              onChanged: (value) {
                ref.read(themeProvider.notifier).toggleTheme(value);
              },
              secondary: const Icon(Icons.dark_mode_outlined),
            ),
            const Divider(height: 1),
            SwitchListTile(
              title: const Text('Biometric Lock'),
              subtitle: Text(
                _biometricUnavailableReason ??
                    'Unlock app with Fingerprint/FaceID',
              ),
              value: _biometricEnabled,
              onChanged: _biometricStatus == BiometricStatus.available
                  ? _toggleBiometric
                  : null,
              secondary: Icon(
                _biometricStatus == BiometricStatus.available
                    ? Icons.fingerprint
                    : Icons.fingerprint_outlined,
              ),
            ),
          ]),
          const SizedBox(height: 24),

          _buildSectionHeader('Study Reminders'),
          _buildSettingsCard([
            SwitchListTile(
              title: const Text('Daily Study Nudge'),
              subtitle: const Text('Get reminded to keep your streak'),
              value: _remindersEnabled,
              onChanged: _toggleReminders,
              secondary: const Icon(Icons.notifications_active_outlined),
            ),
            if (_remindersEnabled) ...[
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.access_time),
                title: const Text('Reminder Time'),
                trailing: Text(
                  _reminderTime.format(context),
                  style: TextStyle(
                    color: AdaptiveColors.primary(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onTap: _selectTime,
              ),
            ],
          ]),
          const SizedBox(height: 24),

          _buildSectionHeader('AI Tutor (Proxy)'),
          _buildSettingsCard([
            ListTile(
              leading: Icon(
                AppConfig.enableAiProxy && AppConfig.isCloudAuthConfigured
                    ? Icons.cloud_done
                    : Icons.cloud_off,
                color:
                    AppConfig.enableAiProxy && AppConfig.isCloudAuthConfigured
                    ? Colors.green
                    : AdaptiveColors.textSecondary(context),
              ),
              title: const Text('AI Tutor Status'),
              subtitle: Text(
                AppConfig.enableAiProxy && AppConfig.isCloudAuthConfigured
                    ? 'Connected via Supabase Edge Function proxy'
                    : 'Cloud credentials not configured. Go to Cloud Configuration to enable.',
              ),
              trailing: Icon(
                AppConfig.enableAiProxy && AppConfig.isCloudAuthConfigured
                    ? Icons.check_circle
                    : Icons.warning,
                color:
                    AppConfig.enableAiProxy && AppConfig.isCloudAuthConfigured
                    ? Colors.green
                    : Colors.orange,
              ),
              onTap: () {
                if (!AppConfig.enableAiProxy ||
                    !AppConfig.isCloudAuthConfigured) {
                  _showCloudConfigDialog();
                }
              },
            ),
            if (AppConfig.enableAiProxy && AppConfig.isCloudAuthConfigured) ...[
              const Divider(height: 1),
              Consumer(
                builder: (context, ref, _) {
                  final usageAsync = ref.watch(aiUsageProvider);
                  return usageAsync.when(
                    data: (usage) => usage != null
                        ? ListTile(
                            leading: const Icon(Icons.speed_outlined),
                            title: const Text('Hourly Usage'),
                            trailing: Text(
                              '${usage.used} / ${usage.limit}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: usage.remaining > 5
                                    ? AdaptiveColors.textPrimary(context)
                                    : Colors.orange,
                              ),
                            ),
                            subtitle: Text(
                              'Resets in ${(usage.windowSeconds / 60).toInt()} minutes',
                            ),
                          )
                        : const ListTile(
                            leading: Icon(Icons.speed_outlined),
                            title: Text('Hourly Usage'),
                            subtitle: Text('Unlimited (no quota tracking)'),
                          ),
                    loading: () => const ListTile(
                      leading: Icon(Icons.speed_outlined),
                      title: Text('Hourly Usage'),
                      trailing: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    error: (_, __) => const ListTile(
                      leading: Icon(Icons.speed_outlined),
                      title: Text('Hourly Usage'),
                      subtitle: Text('Could not load usage'),
                    ),
                  );
                },
              ),
            ],
          ]),
          const SizedBox(height: 24),

          _buildSectionHeader('Data Management'),
          _buildSettingsCard([
            ListTile(
              leading: Icon(
                Icons.backup_outlined,
                color: AdaptiveColors.primary(context),
              ),
              title: const Text('Backup Data'),
              subtitle: const Text('Export your quiz history and progress'),
              onTap: _showBackupInfo,
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(
                Icons.restore_outlined,
                color: AdaptiveColors.primary(context),
              ),
              title: const Text('Restore Data'),
              subtitle: const Text('Import a previously exported backup'),
              onTap: _showRestoreInfo,
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(
                Icons.upload_file_outlined,
                color: AdaptiveColors.primary(context),
              ),
              title: const Text('Import Questions'),
              subtitle: const Text('Bulk-load questions from JSON or CSV'),
              onTap: () {
                context.push('/settings/import');
              },
            ),
            // Gated behind the same flag that hides the /pyq route and the
            // study-hub entry: this fetches third-party questions into the
            // student bank, so it must not be reachable when pyqDownloads is
            // off (the default) until those sources are re-verified.
            if (FeatureFlags.pyqDownloads) ...[
              const Divider(height: 1),
              ListTile(
                leading: Icon(
                  Icons.download_outlined,
                  color: AdaptiveColors.primary(context),
                ),
                title: const Text('Download NEET PYQs'),
                subtitle: const Text(
                  'Fetch previous year questions from configured sources',
                ),
                onTap: _downloadPyqs,
              ),
            ],
            const Divider(height: 1),
            ListTile(
              leading: Icon(
                Icons.library_books_outlined,
                color: AdaptiveColors.primary(context),
              ),
              title: const Text('Import Official PYQ Bank'),
              subtitle: const Text(
                'Add the bundled previous-year questions to your practice bank',
              ),
              onTap: _isImportingPyqs ? null : _importOfficialPyqs,
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(
                Icons.delete_sweep_outlined,
                color: AdaptiveColors.error(context),
              ),
              title: const Text('Clear All Progress'),
              subtitle: const Text('Reset quiz scores and history'),
              onTap: _showResetConfirmation,
            ),
            if (authState.user != null) ...[
              const Divider(height: 1),
              ListTile(
                leading: Icon(
                  Icons.person_remove_outlined,
                  color: AdaptiveColors.error(context),
                ),
                title: const Text('Delete Account'),
                subtitle: const Text('Permanently remove all your data'),
                onTap: _showDeleteAccountConfirmation,
              ),
            ],
            const Divider(height: 1),
            ListTile(
              leading: Icon(
                Icons.logout,
                color: AdaptiveColors.textSecondary(context),
              ),
              title: const Text('Sign Out'),
              onTap: _confirmSignOut,
            ),
          ]),
          const SizedBox(height: 24),

          _buildSectionHeader('About'),
          _buildSettingsCard([
            const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('NEET Mitos'),
              subtitle: Text('Version 1.0.0'),
            ),
            // Help comes first: two flows in the app previously told users to
            // "contact support" while no such screen or channel existed.
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Help & Support'),
              subtitle: const Text('Answers, contact details, troubleshooting'),
              onTap: _showHelp,
            ),
            ListTile(
              leading: const Icon(Icons.policy_outlined),
              title: const Text('Privacy Policy'),
              subtitle: const Text('What we collect, and your rights'),
              onTap: _showPrivacyPolicy,
            ),
            // Terms had no route out of Settings at all — only the signup
            // checkbox linked them.
            ListTile(
              leading: const Icon(Icons.gavel_outlined),
              title: const Text('Terms of Service'),
              onTap: _showTerms,
            ),
            ListTile(
              leading: const Icon(Icons.cookie_outlined),
              title: const Text('Cookies & Browser Storage'),
              subtitle: const Text('What the web app stores in your browser'),
              onTap: () => context.push('/cookies'),
            ),
            ListTile(
              leading: const Icon(Icons.keyboard_outlined),
              title: const Text('Keyboard shortcuts'),
              subtitle: const Text('Navigate with a physical keyboard'),
              onTap: () => context.push('/shortcuts'),
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('Licenses'),
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'NEET Mitos',
                applicationVersion: '1.0.0',
              ),
            ),
          ]),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AdaptiveColors.textSecondary(context),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: AdaptiveColors.divider(context).withValues(alpha: 0.5),
        ),
      ),
      child: Column(children: children),
    );
  }
}

/// Re-authentication gate for account deletion.
///
/// Password accounts re-enter their password (verified against the stored
/// PBKDF2 hash before anything is deleted); accounts without a local password
/// (guest/federated) type DELETE as the friction step. A failed verification
/// keeps the dialog open with the reason, so an irreversible delete never runs
/// on a guessed or wrong credential.
class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog({
    required this.hasLocalPassword,
    required this.onDelete,
  });

  final bool hasLocalPassword;
  final Future<({bool success, String message})> Function(String password)
      onDelete;

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    if (_busy) return false;
    final text = _controller.text.trim();
    if (widget.hasLocalPassword) return text.isNotEmpty;
    return text.toUpperCase() == 'DELETE';
  }

  Future<void> _confirm() async {
    if (!_canSubmit) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final res = await widget.onDelete(_controller.text.trim());
    if (!mounted) return;
    if (res.success) {
      messenger.showSnackBar(SnackBar(content: Text(res.message)));
      Navigator.of(context).pop();
      return;
    }
    // Keep the dialog open so the user can retry; an irreversible delete must
    // not proceed after a wrong credential.
    setState(() {
      _busy = false;
      _error = res.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete Account?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('This permanently deletes:'),
            const SizedBox(height: 6),
            const Text(
              '• All study data on this device — attempts, DPPs, flashcards, '
              'progress\n'
              '• Your cloud account and its data, if linked\n'
              '• Your consent records',
              style: TextStyle(fontSize: 13, height: 1.45),
            ),
            const SizedBox(height: 10),
            Text(
              'This action is IRREVERSIBLE and cannot be undone.',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AdaptiveColors.error(context),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _controller,
              autofocus: true,
              obscureText: widget.hasLocalPassword,
              autocorrect: false,
              enableSuggestions: false,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _confirm(),
              decoration: InputDecoration(
                labelText: widget.hasLocalPassword
                    ? 'Confirm your password to continue'
                    : 'Type DELETE to continue',
                border: const OutlineInputBorder(),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(
                  fontSize: 12.5,
                  color: AdaptiveColors.error(context),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: const Text('CANCEL'),
        ),
        TextButton(
          onPressed: _canSubmit ? _confirm : null,
          style: TextButton.styleFrom(
            foregroundColor: AdaptiveColors.error(context),
          ),
          child: _busy
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('DELETE PERMANENTLY'),
        ),
      ],
    );
  }
}
