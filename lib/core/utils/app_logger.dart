import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Severity for [AppLog] entries.
enum LogLevel { debug, info, warning, error }

/// Minimal logging layer for an app whose errors were previously swallowed
/// into `debugPrint`.
///
/// - Debug builds: everything prints to the console (same visibility as the
///   old `debugPrint` calls).
/// - Release builds with Sentry attached (via [attachSentry], called from
///   `SentryFlutter.init`): `warning`/`error` also become Sentry events and
///   [breadcrumb]s, so non-fatal failures (sync, downloads, AI calls) are
///   visible in production instead of vanishing.
/// - Release builds without Sentry: logs are dropped — no console noise, no
///   crash-report dependency.
///
/// Never log PII (emails, chat prompts, tokens); these messages land in a
/// third-party service.
abstract final class AppLog {
  static bool _sentryAttached = false;

  /// Called once from `SentryFlutter.init` so [warning]/[error]/[breadcrumb]
  /// know capture is possible.
  static void attachSentry() => _sentryAttached = true;

  static void d(String message) => _emit(LogLevel.debug, message);

  static void i(String message) => _emit(LogLevel.info, message);

  static void w(String message, [Object? error, StackTrace? stackTrace]) =>
      _emit(LogLevel.warning, message, error, stackTrace);

  static void e(String message, Object error, [StackTrace? stackTrace]) =>
      _emit(LogLevel.error, message, error, stackTrace);

  /// Lightweight context marker for flows that are hard to diagnose later
  /// (sync runs, downloads, submit paths). Becomes a Sentry breadcrumb when
  /// attached; console noise in debug builds only.
  static void breadcrumb(String message) {
    if (_sentryAttached) {
      Sentry.addBreadcrumb(Breadcrumb(message: message, level: SentryLevel.info));
    }
    if (kDebugMode) debugPrint('[breadcrumb] $message');
  }

  static void _emit(
    LogLevel level,
    String message, [
    Object? error,
    StackTrace? stackTrace,
  ]) {
    if (kDebugMode) {
      debugPrint('[${level.name}] $message${error != null ? ' — $error' : ''}');
    }
    if (!_sentryAttached) return;
    switch (level) {
      case LogLevel.debug:
      case LogLevel.info:
        break;
      case LogLevel.warning:
        Sentry.captureMessage(
          message,
          level: SentryLevel.warning,
          withScope: (scope) {
            if (error != null) {
              scope.setTag('error_type', error.runtimeType.toString());
            }
            if (stackTrace != null) {
              scope.setExtra(
                'origin_stack',
                stackTrace.toString().split('\n').take(3).join('\n'),
              );
            }
          },
        );
      case LogLevel.error:
        Sentry.captureException(
          error ?? StateError(message),
          stackTrace: stackTrace,
          withScope: (scope) {
            if (error != null) {
              scope.setTag('error_type', error.runtimeType.toString());
            }
            if (stackTrace != null) {
              scope.setExtra(
                'origin_stack',
                stackTrace.toString().split('\n').take(3).join('\n'),
              );
            }
            scope.fingerprint = <String>[message];
          },
        );
    }
  }
}
