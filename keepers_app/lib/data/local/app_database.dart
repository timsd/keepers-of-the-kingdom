import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Lightweight Drift SQLite database storing verse mastery, journal notes,
/// and forged armor state without code-gen friction.
class AppDatabase extends GeneratedDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => const [];

  Future<void> ensureInitialized() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS armor_progress (
        piece_id TEXT PRIMARY KEY NOT NULL,
        forged INTEGER NOT NULL DEFAULT 0,
        forged_at TEXT
      );
    ''');
    await customStatement('''
      CREATE TABLE IF NOT EXISTS verse_progress (
        reference TEXT PRIMARY KEY NOT NULL,
        leitner_box INTEGER NOT NULL DEFAULT 1,
        last_reviewed TEXT
      );
    ''');
    await customStatement('''
      CREATE TABLE IF NOT EXISTS journal_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        reference TEXT NOT NULL,
        note TEXT NOT NULL,
        created_at TEXT NOT NULL
      );
    ''');
  }

  Future<Set<String>> loadForgedArmorIds() async {
    await ensureInitialized();
    final rows = await customSelect(
      'SELECT piece_id FROM armor_progress WHERE forged = 1',
    ).get();
    return rows.map((r) => r.read<String>('piece_id')).toSet();
  }

  Future<void> setArmorForged(String pieceId, bool forged) async {
    await ensureInitialized();
    await customStatement(
      'INSERT INTO armor_progress (piece_id, forged, forged_at) VALUES (?, ?, ?) '
      'ON CONFLICT(piece_id) DO UPDATE SET forged = excluded.forged, forged_at = excluded.forged_at',
      [pieceId, forged ? 1 : 0, DateTime.now().toIso8601String()],
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'keepers_kingdom.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
