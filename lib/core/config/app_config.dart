import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Build-time configuration.
///
/// ## Supplying values — use `--dart-define`, not a bundled `.env`
///
///     flutter build apk --release \
///       --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///       --dart-define=SUPABASE_ANON_KEY=... \
///
/// Values arrive via `String.fromEnvironment`, so they are compiled into the
/// Dart program rather than shipped as a separate asset file.
///
/// ## Why `.env` is no longer an asset
///
/// `.env` used to be listed under `assets:` in pubspec.yaml, which copied it
/// verbatim into the APK/IPA bundle. Anything ever written there — including a
/// key added "just for testing" — shipped to every user and was trivially
/// extractable with `unzip app.apk`.
///
/// That is acceptable *only* for values that are public by design. The Supabase
/// project URL and Supabase **anon** key are public: they are designed to ship
/// in a client and are protected by Row Level Security. They are not secrets.
///
/// The following must NEVER reach this file, `.env`, or `--dart-define`, because
/// a mobile or web client cannot keep an embedded value confidential:
///   * Supabase **service_role** key
///   * Gemini API key
///   * SMTP / email-provider credentials
///   * Any admin token
///
/// Those belong in `supabase secrets set`, and are read only inside Edge
/// Functions.

class _LocalDevConfig {
  static const String _prefsKey = 'dev_cloud_config';

  static String? _cachedUrl;
  static String? _cachedKey;
  static String? _cachedGoogleId;
  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    _loaded = true;

    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_prefsKey);
    if (jsonStr != null) {
      try {
        final map = jsonDecode(jsonStr) as Map<String, dynamic>;
        _cachedUrl = map['supabaseUrl'] as String?;
        _cachedKey = map['supabaseAnonKey'] as String?;
        _cachedGoogleId = map['googleServerClientId'] as String?;
      } catch (_) {}
    }
  }

  static Future<void> save({
    required String supabaseUrl,
    required String supabaseAnonKey,
    String? googleServerClientId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefsKey,
      jsonEncode({
        'supabaseUrl': supabaseUrl,
        'supabaseAnonKey': supabaseAnonKey,
        'googleServerClientId': googleServerClientId,
      }),
    );
    _cachedUrl = supabaseUrl;
    _cachedKey = supabaseAnonKey;
    _cachedGoogleId = googleServerClientId;
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
    _cachedUrl = null;
    _cachedKey = null;
  }

  static String? get url => _cachedUrl;
  static String? get key => _cachedKey;
  static String? get googleId => _cachedGoogleId;
}

/// Build-time configuration.
///
/// ## Supplying values — use `--dart-define`, not a bundled `.env`
///
///     flutter build apk --release \
///       --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///       --dart-define=SUPABASE_ANON_KEY=... \
///
/// Values arrive via `String.fromEnvironment`, so they are compiled into the
/// Dart program rather than shipped as a separate asset file.
///
/// ## Why `.env` is no longer an asset
///
/// `.env` used to be listed under `assets:` in pubspec.yaml, which copied it
/// verbatim into the APK/IPA bundle. Anything ever written there — including a
/// key added "just for testing" — shipped to every user and was trivially
/// extractable with `unzip app.apk`.
///
/// That is acceptable *only* for values that are public by design. The Supabase
/// project URL and Supabase **anon** key are public: they are designed to ship
/// in a client and are protected by Row Level Security. They are not secrets.
///
/// The following must NEVER reach this file, `.env`, or `--dart-define`, because
/// a mobile or web client cannot keep an embedded value confidential:
///   * Supabase **service_role** key
///   * Gemini API key
///   * SMTP / email-provider credentials
///   * Any admin token
///
/// Those belong in `supabase secrets set`, and are read only inside Edge
/// Functions.
class AppConfig {
  static SharedPreferences? _prefs;

  static Future<SharedPreferences> get sharedPreferences async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // ── Supabase ──────────────────────────────────────────────────────────────

  /// Public project URL. Safe to ship.
  static const String _buildTimeSupabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
  );

  /// Publishable/anon key. Safe to ship — RLS is the access control.
  ///
  /// ⚠️ Do NOT pass the service_role key here. It bypasses RLS entirely, and
  /// anything embedded in a shipped client is public.
  static const String _buildTimeSupabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  /// Returns the effective Supabase URL, preferring build-time config, falling back to local dev config.
  static String get supabaseUrl {
    // Build-time config takes precedence (for production builds)
    if (_buildTimeSupabaseUrl.trim().isNotEmpty) {
      return _buildTimeSupabaseUrl;
    }
    // Fall back to local dev config (for development)
    return _LocalDevConfig.url ?? '';
  }

  /// Returns the effective Supabase anon key.
  static String get supabaseAnonKey {
    if (_buildTimeSupabaseAnonKey.trim().isNotEmpty) {
      return _buildTimeSupabaseAnonKey;
    }
    return _LocalDevConfig.key ?? '';
  }

  /// Public OAuth **web** client ID. An Android client ID does not work here:
  /// the native SDK needs the server/web client for the ID-token exchange.
  static const String _buildTimeGoogleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  /// Returns the effective Google server client ID.
  static String get googleServerClientId {
    if (_buildTimeGoogleServerClientId.trim().isNotEmpty) {
      return _buildTimeGoogleServerClientId;
    }
    return _LocalDevConfig.googleId ?? '';
  }

  /// Initialize local dev config (call during app startup)
  static Future<void> initLocalConfig() async {
    await _LocalDevConfig.load();
  }

  /// Save local dev config (for development use)
  static Future<void> saveLocalConfig({
    required String supabaseUrl,
    required String supabaseAnonKey,
    String? googleServerClientId,
  }) async {
    await _LocalDevConfig.save(
      supabaseUrl: supabaseUrl,
      supabaseAnonKey: supabaseAnonKey,
      googleServerClientId: googleServerClientId,
    );
  }

  /// Clear local dev config
  static Future<void> clearLocalConfig() async {
    await _LocalDevConfig.clear();
  }

  /// Check if local dev config is configured
  static bool get isLocalConfigConfigured =>
      _LocalDevConfig.url?.trim().isNotEmpty == true &&
      _LocalDevConfig.key?.trim().isNotEmpty == true;

  /// Check if cloud auth is configured (build-time OR local dev config)
  static bool get isCloudAuthConfigured =>
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;

  /// Check if Google Sign-In is available (requires cloud auth + Google client ID).
  static bool get googleSignInAvailable =>
      isCloudAuthConfigured &&
      supabaseUrl.trim().isNotEmpty &&
      googleServerClientId.trim().isNotEmpty;

  static String get cloudAuthHelpText => isCloudAuthConfigured
      ? 'Cloud sign-in is configured for this build.'
      : 'This build has no cloud credentials configured. Configure via Settings > Cloud Config, or rebuild with '
            '--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=... '
            'to enable cloud sign-in.';

  // ── Feature gates ─────────────────────────────────────────────────────────

  /// Cloud auth auto-enables when credentials are configured (build-time OR local).
  static bool get enableCloudAuth => isCloudAuthConfigured;

  /// Two-factor toggle. Supabase local sign-in handles its own 2FA; this gate
  /// exists so the feature can be pinned off per environment.
  static bool get enableTwoFactor =>
      const bool.fromEnvironment('ENABLE_TWO_FACTOR', defaultValue: true);

  /// ⚠️ Content sync is intentionally OFF for release builds.
  ///
  /// The catalog path had never been exercised against a real Supabase project,
  /// and the delta-cursor / soft-delete / option-decoding defects it carried
  /// (see ContentSyncService) meant an enable would have produced an ungradable
  /// question bank. Flip only after the staging sync matrix passes.
  static const bool enableCloudSync = bool.fromEnvironment(
    'ENABLE_CLOUD_SYNC',
    defaultValue: false,
  );

  /// ⚠️ AI proxy is intentionally OFF for release builds.
  ///
  /// The proxy spends a shared Gemini key on behalf of callers, so it needs the
  /// rate-limit and origin-allowlist configuration verified in staging first.
  static const bool enableAiProxy = bool.fromEnvironment(
    'ENABLE_AI_PROXY',
    defaultValue: false,
  );
}
