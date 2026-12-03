// lib/src/data/app_database.dart
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'notebook_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Notebooks, Sources, Chunks, ChatMessages])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      for (final stmt in fts5MigrationSql.split(';').where((s) => s.trim().isNotEmpty)) {
        await customStatement('${stmt.trim()};');
      }
    },
    onUpgrade: (Migrator m, int from, int to) async {
      // Future migrations
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'mitos_notebook.sqlite3'));
    return NativeDatabase.createInBackground(file);
  });
}

@riverpod
AppDatabase appDatabase(AppDatabaseRef ref) {
  return AppDatabase();
}
