import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._();
  AppDatabase._();
  Database? _db;

  Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'taskflow.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''CREATE TABLE profiles_local (
      id TEXT PRIMARY KEY, email TEXT, full_name TEXT,
      role TEXT, department TEXT, avatar_url TEXT, cached_at INTEGER)''');
    await db.execute('''CREATE TABLE tasks_local (
      id TEXT PRIMARY KEY, name TEXT, description TEXT,
      assigned_to TEXT, created_by TEXT, status TEXT,
      requires_photo INTEGER DEFAULT 0, due_date INTEGER,
      qr_code TEXT, created_at INTEGER, updated_at INTEGER,
      local_updated_at INTEGER, is_deleted INTEGER DEFAULT 0,
      is_dirty INTEGER DEFAULT 0)''');
    await db.execute('CREATE INDEX idx_local_dirty ON tasks_local(is_dirty)');
    await db.execute('''CREATE TABLE task_completions_local (
      id TEXT PRIMARY KEY, task_id TEXT, completed_by TEXT,
      photo_urls TEXT, notes TEXT, status TEXT,
      completed_at INTEGER, synced_at INTEGER, is_dirty INTEGER DEFAULT 0)''');
    await db.execute('''CREATE TABLE sync_queue (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      operation TEXT NOT NULL, table_name TEXT NOT NULL,
      record_id TEXT NOT NULL, payload TEXT NOT NULL,
      created_at INTEGER NOT NULL, synced INTEGER DEFAULT 0,
      retry_count INTEGER DEFAULT 0, last_error TEXT)''');
  }

  Future<void> close() async => (await db).close();
}
