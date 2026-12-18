import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

/// Local SQL store used by the AI agent to aggregate and query app data.
/// This is the app's OWN database — not external systems.
class SqlDatabase {
  static Database? _db;

  static Future<Database> get instance async {
    if (_db != null) return _db!;
    final path = p.join(await getDatabasesPath(), 'goalzone_ai.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE matches_log (
            id TEXT PRIMARY KEY,
            home_team TEXT,
            away_team TEXT,
            home_score INTEGER,
            away_score INTEGER,
            league TEXT,
            status TEXT,
            match_date TEXT,
            synced_at TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE stats_daily (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            day TEXT,
            live_count INTEGER,
            finished_count INTEGER,
            notes TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE ai_memory (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            question TEXT,
            answer TEXT,
            created_at TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE donations_log (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            amount REAL,
            currency TEXT,
            type TEXT,
            status TEXT,
            created_at TEXT
          )
        ''');
      },
    );
    return _db!;
  }

  static Future<void> upsertMatch(Map<String, dynamic> row) async {
    final db = await instance;
    await db.insert('matches_log', row, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<Map<String, dynamic>>> recentMatches({int limit = 20}) async {
    final db = await instance;
    return db.query('matches_log', orderBy: 'match_date DESC', limit: limit);
  }

  static Future<void> logAi(String q, String a) async {
    final db = await instance;
    await db.insert('ai_memory', {
      'question': q,
      'answer': a,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  static Future<List<Map<String, dynamic>>> aiHistory({int limit = 30}) async {
    final db = await instance;
    return db.query('ai_memory', orderBy: 'id DESC', limit: limit);
  }

  static Future<void> logDonation(double amount, String type, String status) async {
    final db = await instance;
    await db.insert('donations_log', {
      'amount': amount,
      'currency': 'MAD',
      'type': type,
      'status': status,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  /// Run safe read-only aggregate queries for the AI agent
  static Future<Map<String, dynamic>> aggregateSummary() async {
    final db = await instance;
    final matchCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM matches_log'),
        ) ??
        0;
    final liveCount = Sqflite.firstIntValue(
          await db.rawQuery("SELECT COUNT(*) FROM matches_log WHERE status = 'live'"),
        ) ??
        0;
    final donationSum = await db.rawQuery(
      'SELECT IFNULL(SUM(amount),0) as total FROM donations_log WHERE status = ?',
      ['success'],
    );
    final totalDonations = (donationSum.first['total'] as num?)?.toDouble() ?? 0;
    return {
      'matches_stored': matchCount,
      'live_matches': liveCount,
      'donations_total_mad': totalDonations,
    };
  }
}
