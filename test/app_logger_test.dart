import 'package:flutter_test/flutter_test.dart';
import 'package:neet_mitos/core/utils/app_logger.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppLog', () {
    test('all levels are safe without Sentry attached', () {
      // Without attachSentry() the logger must degrade to console-only and
      // never throw — most call sites are fire-and-forget catch blocks.
      expect(() {
        AppLog.d('debug');
        AppLog.i('info');
        AppLog.w('warning', StateError('boom'));
        AppLog.e('error', StateError('boom'), StackTrace.current);
        AppLog.breadcrumb('crumb');
      }, returnsNormally);
    });

    test('attachSentry keeps logging non-throwing (no DSN in tests)', () {
      AppLog.attachSentry();
      expect(() {
        AppLog.w('warning after attach', Exception('x'));
        AppLog.e('error after attach', Exception('x'));
        AppLog.breadcrumb('crumb after attach');
      }, returnsNormally);
    });
  });
}
