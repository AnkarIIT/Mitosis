// lib/src/data/notebook_tables.dart
import 'package:drift/drift.dart';

/// ==========================================
/// TABLES
/// ==========================================

class Notebooks extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  @override
  Set<Column> get primaryKey => {id};
}

class Sources extends Table {
  TextColumn get id => text()();
  TextColumn get notebookId => text().references(Notebooks, #id, onDelete: KeyAction.cascade)();
  TextColumn get fileName => text()();
  TextColumn get filePath => text()();
  TextColumn get sha256 => text()();
  IntColumn get pageCount => integer()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get errorMessage => text().nullable()();
  DateTimeColumn get addedAt => dateTime()();
  DateTimeColumn get indexedAt => dateTime().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

class Chunks extends Table {
  TextColumn get id => text()();
  TextColumn get sourceId => text().references(Sources, #id, onDelete: KeyAction.cascade)();
  IntColumn get page => integer()();
  IntColumn get ordinal => integer()();
  IntColumn get tokenCount => integer()();
  TextColumn get content => text().named('text')(); // 'text' is reserved, use named()
  @override
  Set<Column> get primaryKey => {id};
}

class ChatMessages extends Table {
  TextColumn get id => text()();
  TextColumn get notebookId => text().references(Notebooks, #id, onDelete: KeyAction.cascade)();
  TextColumn get role => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get createdAt => dateTime()();
  @override
  Set<Column> get primaryKey => {id};
}

/// ==========================================
/// FTS5 VIRTUAL TABLE + TRIGGERS (raw SQL)
/// ==========================================

const fts5MigrationSql = '''
-- FTS5 virtual table for BM25 search
CREATE VIRTUAL TABLE chunks_fts USING fts5(
  content,
  content='chunks',
  content_rowid='rowid',
  tokenize='unicode61'
);

-- Triggers to keep FTS in sync with chunks table
CREATE TRIGGER chunks_fts_insert AFTER INSERT ON chunks BEGIN
  INSERT INTO chunks_fts(rowid, content) VALUES (new.rowid, new.content);
END;

CREATE TRIGGER chunks_fts_delete AFTER DELETE ON chunks BEGIN
  INSERT INTO chunks_fts(chunks_fts, rowid, content) VALUES ('delete', old.rowid, old.content);
END;

CREATE TRIGGER chunks_fts_update AFTER UPDATE ON chunks BEGIN
  INSERT INTO chunks_fts(chunks_fts, rowid, content) VALUES ('delete', old.rowid, old.content);
  INSERT INTO chunks_fts(rowid, content) VALUES (new.rowid, new.content);
END;
''';
