import 'package:sqflite/sqflite.dart';
import '../../../../core/database/app_database.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheUser(UserModel user);
  Future<UserModel?> getCachedUser();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  @override
  Future<void> cacheUser(UserModel user) async {
    final db = await AppDatabase.instance.db;
    await db.insert('profiles_local', user.toLocalMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<UserModel?> getCachedUser() async {
    final db = await AppDatabase.instance.db;
    final rows = await db.query('profiles_local', limit: 1, orderBy: 'cached_at DESC');
    if (rows.isEmpty) return null;
    final row = rows.first;
    return UserModel(
      id: row['id'] as String,
      email: row['email'] as String,
      fullName: row['full_name'] as String? ?? '',
      role: row['role'] as String? ?? 'employee',
      department: row['department'] as String?,
      avatarUrl: row['avatar_url'] as String?,
    );
  }
}
