import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/drift_database.dart' as db;
import '../database/tables/consent_records_table.dart';
import '../services/auth_service.dart';
import 'core_providers.dart';
import 'service_providers.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  awaiting2FA,
  error,
}

class AuthState {
  final db.User? user;
  final AuthStatus status;
  final String? error;
  final bool isGuest;

  /// True when the signed-in user has not yet accepted the current version of
  /// the terms/privacy documents. The router gates navigation on the
  /// re-consent screen until [AuthNotifier.acceptUpdatedConsent] runs.
  final bool needsReconsent;

  AuthState({
    this.user,
    this.status = AuthStatus.initial,
    this.error,
    this.isGuest = false,
    this.needsReconsent = false,
  });

  bool get isLoggedIn => user != null || isGuest;

  AuthState copyWith({
    db.User? user,
    bool clearUser = false,
    AuthStatus? status,
    String? error,
    bool? isGuest,
    bool? needsReconsent,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      status: status ?? this.status,
      error: error,
      isGuest: isGuest ?? this.isGuest,
      needsReconsent: needsReconsent ?? this.needsReconsent,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;
  final db.AppDatabase _db;
  AuthNotifier(this._authService, this._db) : super(AuthState()) {
    checkAuth();
  }

  Future<void> checkAuth() async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    final user = await _authService.tryAutoLogin();
    if (user != null) {
      final consented = await _hasCurrentConsent(user);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
        isGuest: false,
        needsReconsent: !consented,
      );
      return;
    }

    state = state.copyWith(
      status: AuthStatus.unauthenticated,
      isGuest: false,
      clearUser: true,
    );
  }

  Future<void> continueAsGuest() async {
    state = state.copyWith(
      status: AuthStatus.authenticated,
      clearUser: true,
      isGuest: true,
      error: null,
    );
  }

  Future<bool> register({
    required String email,
    required String username,
    required String password,
    String? fullName,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    final result = await _authService.register(
      email: email,
      username: username,
      password: password,
      fullName: fullName,
    );

    if (result.success) {
      await _authService.saveSession(result.user!.id);
      final consented = await _hasCurrentConsent(result.user!);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: result.user,
        isGuest: false,
        error: null,
        needsReconsent: !consented,
      );
      return true;
    }

    state = state.copyWith(
      status: AuthStatus.unauthenticated,
      error: result.message,
      isGuest: false,
    );
    return false;
  }

  Future<bool> login({required String email, required String password}) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    final result = await _authService.login(email: email, password: password);

    if (result.success) {
      if (result.user?.isTwoFactorEnabled == true) {
        final otpResult = await _authService.sendLogin2FAEmail(result.user!.id);
        if (otpResult.success) {
          state = state.copyWith(
            status: AuthStatus.awaiting2FA,
            user: result.user,
            isGuest: false,
            error: null,
          );
          return true;
        } else {
          state = state.copyWith(
            status: AuthStatus.unauthenticated,
            error: otpResult.message,
            isGuest: false,
          );
          return false;
        }
      }

      await _authService.saveSession(result.user!.id);
      final consented = await _hasCurrentConsent(result.user!);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: result.user,
        isGuest: false,
        error: null,
        needsReconsent: !consented,
      );
      return true;
    }

    state = state.copyWith(
      status: AuthStatus.unauthenticated,
      error: result.message,
      isGuest: false,
    );
    return false;
  }

  Future<bool> verifyLogin2FA(String code) async {
    final user = state.user;
    if (user == null) return false;

    state = state.copyWith(status: AuthStatus.loading, error: null);
    final result = await _authService.verifyLogin2FA(user.id, code);

    if (result.success) {
      await _authService.saveSession(result.user!.id);
      final consented = await _hasCurrentConsent(result.user!);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: result.user,
        isGuest: false,
        error: null,
        needsReconsent: !consented,
      );
      return true;
    }

    state = state.copyWith(
      status: AuthStatus.awaiting2FA,
      error: result.message,
    );
    return false;
  }

  Future<bool> resendLogin2FA() async {
    final user = state.user;
    if (user == null) return false;

    state = state.copyWith(status: AuthStatus.loading, error: null);
    final result = await _authService.sendLogin2FAEmail(user.id);
    state = state.copyWith(
      status: AuthStatus.awaiting2FA,
      error: result.success ? null : result.message,
    );
    return result.success;
  }

  Future<bool> enable2FA(String email) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    final result = await _authService.enable2FA(email);
    state = state.copyWith(
      status: AuthStatus.authenticated,
      error: result.message,
    );
    return result.success;
  }

  Future<bool> confirmEnable2FA(String email, String code) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    final result = await _authService.confirmEnable2FA(email, code);

    if (result.success) {
      final user = await _db.getUserByEmail(email.trim().toLowerCase());
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
        isGuest: false,
        error: null,
      );
      return true;
    }

    state = state.copyWith(
      status: AuthStatus.unauthenticated,
      error: result.message,
    );
    return false;
  }

  Future<bool> disable2FA() async {
    final user = state.user;
    if (user == null) return false;

    final result = await _authService.disable2FA(user.id);
    if (result.success) {
      final updated = await _db.getUserById(user.id);
      state = state.copyWith(user: updated, error: null);
    } else {
      state = state.copyWith(error: result.message);
    }
    return result.success;
  }

  Future<bool> toggle2FA(bool enabled) async {
    if (state.user == null) return false;

    if (enabled) {
      return await enable2FA(state.user!.email!);
    } else {
      return await disable2FA();
    }
  }

  Future<bool> resetPassword(String email) async {
    final result = await _authService.sendPasswordReset(email: email);
    state = state.copyWith(error: result.message);
    return result.success;
  }

  Future<bool> verifyResetCode({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    final result = await _authService.resetPassword(
      email: email,
      code: code,
      newPassword: newPassword,
    );

    if (result.success) {
      await _authService.saveSession(result.user!.id);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: result.user,
        isGuest: false,
        error: null,
      );
      return true;
    }

    state = state.copyWith(
      status: AuthStatus.unauthenticated,
      error: result.message,
    );
    return false;
  }

  Future<void> logout() async {
    await _authService.logout();
    state = AuthState(status: AuthStatus.unauthenticated);
  }

  /// True when [user] has accepted the *current* version of both gated
  /// documents. A version bump flips this false and the router gates
  /// navigation on the re-consent screen until [acceptUpdatedConsent] runs.
  Future<bool> _hasCurrentConsent(db.User user) async {
    try {
      final terms = await _db.hasAcceptedConsent(
        user.id,
        document: ConsentDocument.terms,
        version: ConsentDocument.termsVersion,
      );
      final privacy = await _db.hasAcceptedConsent(
        user.id,
        document: ConsentDocument.privacy,
        version: ConsentDocument.privacyVersion,
      );
      return terms && privacy;
    } catch (_) {
      // An audit-read failure must never lock a user out of their own data.
      return true;
    }
  }

  /// Records acceptance of the current terms + privacy versions and clears the
  /// re-consent gate. Writes are best-effort, matching signup consent.
  Future<void> acceptUpdatedConsent() async {
    final user = state.user;
    if (user == null) return;
    for (final entry in const [
      (ConsentDocument.terms, ConsentDocument.termsVersion),
      (ConsentDocument.privacy, ConsentDocument.privacyVersion),
    ]) {
      try {
        await _db.recordConsent(user.id, document: entry.$1, version: entry.$2);
      } catch (_) {
        // Never block the user on an audit write.
      }
    }
    state = state.copyWith(needsReconsent: false);
  }

  /// Deletes the account only after re-authenticating with [password] when the
  /// signed-in account has a local password. Federated/guest accounts carry no
  /// local password and delete without a second factor. A wrong password
  /// returns success=false with the verifier's message so the UI can re-prompt
  /// instead of performing an irreversible delete.
  Future<({bool success, String message})> deleteAccountReauth(
    String password,
  ) async {
    final user = state.user;
    if (user == null) {
      return (success: false, message: 'No account is signed in.');
    }
    final hash = user.passwordHash;
    final hasLocalPassword =
        hash != null && hash.isNotEmpty && hash != kGooglePasswordSentinel;
    if (hasLocalPassword) {
      final verify = await _authService.verifyPasswordForUser(
        user.id,
        password,
      );
      if (!verify.ok) {
        return (success: false, message: verify.message);
      }
    }
    return deleteAccount();
  }

  /// Permanently deletes the account.
  ///
  /// Ordering is deliberate and load-bearing:
  ///   1. Cloud account is deleted **best-effort** — its failure is reported,
  ///      never fatal.
  ///   2. Local data is wiped **unconditionally**.
  ///   3. The configured email session is signed out.
  ///
  /// ## Why local wipe must not depend on the cloud call
  /// The previous implementation let a cloud failure throw out of the `try`,
  /// which aborted the method *before* `clearAllUserData()`. A user with a
  /// `supabaseId` but no valid cloud session — an ordinary state after a token
  /// expiry — could never delete their own study data. That is a data-retention
  /// defect, not a UX inconvenience.
  ///
  Future<({bool success, String message})> deleteAccount() async {
    final user = state.user;
    if (user == null) {
      return (success: false, message: 'No account is signed in.');
    }

    // ── 1. Cloud deletion, best-effort ──────────────────────────────────
    String? cloudWarning;
    final supabaseId = user.supabaseId;
    if (supabaseId != null && supabaseId.isNotEmpty) {
      final result = await _authService.deleteCloudAccountBySupabaseId(
        supabaseId,
      );
      if (!result.success) cloudWarning = result.message;
    }

    // ── 2. Local wipe, unconditional ────────────────────────────────────
    // Runs even when the cloud call failed, and is allowed to surface its own
    // failure — if the wipe itself errors the user must not be told the account
    // is gone.
    try {
      await _db.clearAllUserData(user.id);
    } catch (error) {
      return (success: false, message: 'Could not remove local data: $error');
    }

    // ── 3. Sign out of every provider ───────────────────────────────────
    await _authService.logout();
    state = AuthState(status: AuthStatus.unauthenticated);

    return (success: true, message: cloudWarning ?? 'Account deleted');
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  final db = ref.watch(databaseProvider);
  return AuthNotifier(authService, db);
});
