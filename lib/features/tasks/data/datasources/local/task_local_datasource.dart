import 'package:sqflite/sqflite.dart';
import '../../../../../core/database/app_database.dart';
import '../../models/task_model.dart';

abstract class TaskLocalDataSource {
  Future<List<TaskModel>> getCachedTasks();
  Future<void> cacheTasks(List<TaskModel> tasks);
  Future<void> cacheTask(TaskModel task);
  Future<void> markDeleted(String id);
}

class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  @override
  Future<List<TaskModel>> getCachedTasks() async {
    final db = await AppDatabase.instance.db;
    final rows = await db.query(
      'tasks_local',
      where: 'is_deleted = 0',
      orderBy: 'created_at DESC',
    );
    return rows.map(TaskModel.fromLocalMap).toList();
  }

  @override
  Future<void> cacheTasks(List<TaskModel> tasks) async {
    final db = await AppDatabase.instance.db;
    final batch = db.batch();
    for (final t in tasks) {
      batch.insert(
        'tasks_local',
        t.toLocalMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<void> cacheTask(TaskModel task) async {
    final db = await AppDatabase.instance.db;
    await db.insert(
      'tasks_local',
      task.toLocalMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> markDeleted(String id) async {
    final db = await AppDatabase.instance.db;
    await db.update(
      'tasks_local',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
