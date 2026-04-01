import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class SqliteService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    String path = join(await getDatabasesPath(), 'mindlock.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE app_sessions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            package_name TEXT,
            start_time INTEGER,
            end_time INTEGER,
            duration_seconds INTEGER,
            profile_type TEXT,
            date TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE relapses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            package_name TEXT,
            timestamp INTEGER,
            minutes_over_limit INTEGER,
            trigger TEXT,
            punishment_applied TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE xp_log (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            timestamp INTEGER,
            action TEXT,
            xp_delta INTEGER,
            running_total INTEGER
          )
        ''');
        await db.execute('''
          CREATE TABLE coach_insights (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            type TEXT,
            message TEXT,
            actions TEXT,
            generated_at INTEGER,
            dismissed INTEGER
          )
        ''');
      },
    );
  }

  Future<void> logSession(String packageName, int duration, String profileType) async {
    final db = await database;
    await db.insert('app_sessions', {
      'package_name': packageName,
      'start_time': DateTime.now().subtract(Duration(seconds: duration)).millisecondsSinceEpoch,
      'end_time': DateTime.now().millisecondsSinceEpoch,
      'duration_seconds': duration,
      'profile_type': profileType,
      'date': DateTime.now().toIso8601String().split('T')[0],
    });
  }

  Future<int> getTodayUsageSeconds(String packageName) async {
    final db = await database;
    String today = DateTime.now().toIso8601String().split('T')[0];
    final List<Map<String, dynamic>> maps = await db.query(
      'app_sessions',
      columns: ['SUM(duration_seconds) as total'],
      where: 'package_name = ? AND date = ?',
      whereArgs: [packageName, today],
    );
    if (maps.isEmpty || maps[0]['total'] == null) return 0;
    return maps[0]['total'] as int;
  }

  Future<List<Map<String, dynamic>>> getDailyUsageHeatmap() async {
    final db = await database;
    // Implementation for heatmap data extraction
    return await db.query('app_sessions');
  }
}
