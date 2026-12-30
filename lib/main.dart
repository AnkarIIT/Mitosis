import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import 'core/config/app_config.dart';
import 'core/database/question_repository.dart';
import 'core/providers/providers.dart' as app_providers;
import 'core/providers/bootstrap_provider.dart';
import 'core/providers/settings_providers.dart';
import 'core/router/app_router.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
import 'core/constants/starter_flashcards.dart';
import 'core/utils/app_logger.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Use locally-bundled Inter/Poppins fonts instead of downloading them from
  // fonts.gstatic.com at runtime. This avoids network failures and guarantees
  // consistent typography on every launch.
  GoogleFonts.config.allowRuntimeFetching = false;

  // ⚠️ No runtime `.env` load.
  //
  // `.env` used to be a bundled asset (listed under `assets:` in pubspec.yaml),
  // which copied it verbatim into every APK/IPA — anything written there, even
  // a key added "just to test", was extractable with `unzip app.apk`.
  //
  // Configuration now arrives at BUILD time via `--dart-define` and is compiled
  // into the Dart program (see lib/core/config/app_config.dart). A missing
  // `.env` is the correct state for a release build, not a warning.
  //
  // For local development, either pass the same flags to `flutter run`, or — if
  // you want a convenience file — load it HERE and read it explicitly. Do not
  // re-add `.env` to the assets list.

  // Initialize notification service with timeout
  try {
    await NotificationService().init().timeout(
      const Duration(seconds: 5),
      onTimeout: () => debugPrint('⚠️ Notification Service Timeout'),
    );
  } catch (e) {
    AppLog.e('Notification service init failed', e);
  }

  final container = ProviderContainer();

  // Preload onboarding flag so GoRouter redirect stays synchronous.
  try {
    final prefs = await SharedPreferences.getInstance();
    container.read(onboardingCompleteProvider.notifier).state =
        prefs.getBool('onboarding_complete') ?? false;
  } catch (e) {
    AppLog.w('Onboarding flag preload failed', e);
  }

  // Load any Cloud Config saved via Settings > Cloud Configuration. Nothing
  // called this before, so credentials saved in a previous session were
  // persisted to SharedPreferences but never read back: after a restart
  // isCloudAuthConfigured was false and cloud sign-in silently stayed off.
  try {
    await AppConfig.initLocalConfig();
  } catch (e) {
    AppLog.w('Local cloud config load failed', e);
  }

  // Crash reporting is opt-in via build define (no DSN in repo). Without a
  // DSN the app runs exactly as before; with one, crashes land in Sentry.
  const sentryDsn = String.fromEnvironment('SENTRY_DSN');
  if (sentryDsn.isEmpty) {
    runApp(
      UncontrolledProviderScope(container: container, child: const MyApp()),
    );
  } else {
    await SentryFlutter.init(
      (options) {
        options.dsn = sentryDsn;
        options.tracesSampleRate = 1.0;
        options.attachStacktrace = true;
        // PII-safe by default: user emails/chat prompts must not ride along
        // in crash payloads.
        options.sendDefaultPii = false;
        AppLog.attachSentry();
      },
      appRunner: () => runApp(
        UncontrolledProviderScope(container: container, child: const MyApp()),
      ),
    );
  }

  // Defer Supabase initialization to background (non-blocking)
  _initSupabaseBackground(container);
  _backgroundInit(container);
}

Future<void> _initSupabaseBackground(ProviderContainer container) async {
  if (!AppConfig.enableCloudAuth) {
    container.read(bootstrapStatusProvider.notifier).state =
        BootstrapStatus.readyOffline;
    return;
  }

  try {
    final url = AppConfig.supabaseUrl;
    final key = AppConfig.supabaseAnonKey;
    await supabase.Supabase.initialize(url: url, publishableKey: key).timeout(
      const Duration(seconds: 5),
      onTimeout: () {
        debugPrint('⚠️ Supabase init timeout - continuing offline');
        throw TimeoutException('Supabase init timeout');
      },
    );
    debugPrint('✅ Supabase initialized');
    container.read(bootstrapStatusProvider.notifier).state =
        BootstrapStatus.readyWithCloud;
  } on TimeoutException {
    debugPrint('⚠️ Supabase init timeout - continuing offline');
    container.read(bootstrapStatusProvider.notifier).state =
        BootstrapStatus.cloudUnavailable;
  } catch (e) {
    AppLog.w('Supabase init failed — continuing offline', e);
    container.read(bootstrapStatusProvider.notifier).state =
        BootstrapStatus.cloudUnavailable;
  }
}

Future<void> _backgroundInit(ProviderContainer container) async {
  // Heal any previously-scheduled daily study nudge that was lost (e.g. by an
  // old build or a reboot before the boot receiver existed).
  try {
    await NotificationService().ensureDailyReminderScheduled();
  } catch (e) {
    AppLog.w('Daily nudge re-assert failed', e);
  }

  try {
    final repository = container.read(questionRepositoryProvider);
    await repository.importBundledQuestions(
      'assets/questions/neet_sample_10.json',
    );
    await repository.insertSampleQuestions();

    // Seed starter flashcard deck if empty.
    final db = container.read(app_providers.databaseProvider);
    final existing = await db.getAllFlashcards();
    if (existing.isEmpty) {
      await db.insertFlashcardsBatch(getStarterFlashcards());
      debugPrint('Seeded ${getStarterFlashcards().length} starter flashcards');
    }

    debugPrint('Background seeding complete');
  } catch (e) {
    AppLog.e('Background seeding failed', e);
  }

  // Cloud content sync is optional and OFF by default.
  // If the user later enables cloud sync in Settings, the provider
  // will initialize Supabase and sync at that time.
  if (AppConfig.enableCloudSync) {
    try {
      final contentSync = container.read(
        app_providers.contentSyncServiceProvider,
      );
      if (contentSync != null) {
        await contentSync.syncCatalog();
        container.invalidate(app_providers.allQuestionsProvider);
        debugPrint('Content catalog sync complete');
      }
    } catch (e) {
      AppLog.e('Content catalog sync failed', e);
    }
  }
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
  bool _needsBiometric = false;
  bool _splashDone = false;
  DateTime? _lastUnlockTime;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startSplash();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _startSplash() {
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() => _splashDone = true);
        _checkBiometricLock();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _splashDone) {
      _checkBiometricLock();
    }
  }

  Future<void> _checkBiometricLock() async {
    // Biometric lock is not supported on web — never engage the lock overlay.
    if (kIsWeb) return;
    final bioService = ref.read(app_providers.biometricServiceProvider);
    final isEnabled = await bioService.isBiometricEnabled();

    // Ignore spurious resume checks immediately after a successful unlock.
    if (_lastUnlockTime != null) {
      final elapsed = DateTime.now().difference(_lastUnlockTime!);
      if (elapsed.inSeconds < 2) {
        debugPrint(
          '🔐 Biometric check skipped: cooldown ${elapsed.inSeconds}s',
        );
        return;
      }
      _lastUnlockTime = null;
    }

    debugPrint(
      '🔐 Biometric lock check: enabled=$isEnabled, needsBiometric=$_needsBiometric',
    );

    if (isEnabled) {
      // Defer authentication to the lock overlay so the UI is not blocked
      // and failures do not permanently lock the user out of the app.
      setState(() => _needsBiometric = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(app_providers.themeProvider);

    if (!_splashDone) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: const _BrandedSplash(),
      );
    }

    return MaterialApp.router(
      title: 'NEET Mitos Free',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) {
        final content = child ?? const SizedBox.shrink();
        if (!_needsBiometric) return content;
        // Overlay ON TOP of the router content. Returning the lock screen
        // instead unmounts the Navigator subtree, discarding in-progress
        // quiz/CBT screen state whenever the app locks.
        return Stack(
          children: [
            content,
            Positioned.fill(
              child: _BiometricLockOverlay(
                onUnlock: () {
                  _lastUnlockTime = DateTime.now();
                  if (mounted) {
                    setState(() => _needsBiometric = false);
                  }
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BrandedSplash extends StatelessWidget {
  const _BrandedSplash();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.school_rounded,
                size: 48,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'NEET Mitos',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AdaptiveColors.textPrimary(context),
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your NEET prep companion',
              style: TextStyle(
                fontSize: 14,
                color: AdaptiveColors.textSecondary(context),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BiometricLockOverlay extends ConsumerStatefulWidget {
  final VoidCallback onUnlock;

  const _BiometricLockOverlay({required this.onUnlock});

  @override
  ConsumerState<_BiometricLockOverlay> createState() =>
      _BiometricLockOverlayState();
}

class _BiometricLockOverlayState extends ConsumerState<_BiometricLockOverlay> {
  bool _authenticating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _authenticate();
  }

  Future<void> _authenticate() async {
    setState(() {
      _authenticating = true;
      _error = null;
    });

    final bioService = ref.read(app_providers.biometricServiceProvider);
    final success = await bioService.authenticate();
    debugPrint('🔐 Overlay biometric auth result: $success');

    if (mounted) {
      setState(() => _authenticating = false);
      if (success) {
        widget.onUnlock();
      } else {
        setState(() => _error = 'Authentication failed. Tap to retry.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Plain Scaffold (no nested MaterialApp): this is stacked over the real
    // router content, which already provides theme and Material ancestors.
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary,
              AppColors.primary.withValues(alpha: 0.8),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.lock_outline,
                  size: 48,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'App Locked',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Authenticate to continue',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 32),
              if (_authenticating)
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              else ...[
                SizedBox(
                  width: 220,
                  child: ElevatedButton.icon(
                    onPressed: _authenticate,
                    icon: const Icon(Icons.fingerprint),
                    label: const Text('UNLOCK'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: 220,
                  child: OutlinedButton.icon(
                    onPressed: _authenticateWithDeviceCredential,
                    icon: const Icon(Icons.pin_outlined, color: Colors.white),
                    label: const Text(
                      'USE PIN',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.4),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(
                  _error!,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _authenticateWithDeviceCredential() async {
    setState(() {
      _authenticating = true;
      _error = null;
    });

    final bioService = ref.read(app_providers.biometricServiceProvider);
    final success = await bioService.authenticateWithDeviceCredential();
    debugPrint('🔐 Overlay device credential auth result: $success');

    if (mounted) {
      setState(() => _authenticating = false);
      if (success) {
        widget.onUnlock();
      } else {
        setState(() => _error = 'Authentication failed. Tap to retry.');
      }
    }
  }
}
