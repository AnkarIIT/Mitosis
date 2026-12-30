import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neet_mitos/core/database/drift_database.dart';

/// Migration-safety smoke tests for the local Drift database.
///
/// A local-first app's worst failure mode is an upgrade that destroys or
/// corrupts user data, and schema v43 has accumulated 40+ incremental blocks —
/// some ordered out of sequence, wrapped in defensive try/catch healing. These
/// tests exercise the highest-risk paths without hand-reconstructing historical
/// schemas (full per-version schema tests would need `drift_dev
/// make-migrations` exports — a documented follow-up):
///
/// 1. Fresh install lands on the current schema version.
/// 2. Re-opening the same file is stable and keeps data.
/// 3. A database stamped with an OLDER user_version but newer tables (the
///    "desync" state the migration code explicitly tries to heal) upgrades to
///    the current version without throwing and without losing data.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late String dbPath;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('mitos_migration_test');
    dbPath = '${tempDir.path}${Platform.pathSeparator}app.db';
  });

  tearDown(() {
    tempDir.deleteSync(recursive: true);
  });

  AppDatabase open() => AppDatabase(NativeDatabase(File(dbPath)));

  Future<int> userVersion(AppDatabase db) async {
    final row = await db
        .customSelect('PRAGMA user_version')
        .getSingle();
    return row.data['user_version'] as int;
  }

  Future<int> insertUser(AppDatabase db, String username) async {
    final row = await db.into(db.users).insert(
          UsersCompanion.insert(username: username),
        );
    return row;
  }

  test('a fresh install lands on the current schema version', () async {
    final db = open();
    addTearDown(db.close);
    expect(await userVersion(db), db.schemaVersion);
  });

  test('re-opening the same file is stable and keeps data', () async {
    final first = open();
    final userId = await insertUser(first, 'stability');
    await first.close();

    final second = open();
    addTearDown(second.close);
    expect(await userVersion(second), second.schemaVersion);
    final users = await second.select(second.users).get();
    expect(users.map((u) => u.id), contains(userId));
  });

  test('a desynced older user_version heals to current without data loss',
      () async {
    // Build a current-schema database, then rewind its version stamp to
    // simulate the state the defensive migration blocks exist for: tables
    // already carry newer columns while the version counter claims an older
    // schema. Re-opening must run the upgrade chain (from=42 -> current),
    // tolerate the redundant ALTERs via the safe-add helpers, restore the
    // version stamp, and keep the user's row.
    final first = open();
    final userId = await insertUser(first, 'desync');
    await first.customStatement('PRAGMA user_version = ${first.schemaVersion - 1}');
    await first.close();

    final second = open();
    addTearDown(second.close);

    expect(await userVersion(second), second.schemaVersion);
    final users = await second.select(second.users).get();
    expect(users.map((u) => u.id), contains(userId));
  });
}
