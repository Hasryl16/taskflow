import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../../core/errors/exceptions.dart';
import '../../models/task_model.dart';
import '../../models/task_completion_model.dart';

abstract class TaskRemoteDataSource {
  Future<List<TaskModel>> getAllTasks({String? statusFilter, String? assigneeFilter});
  Future<TaskModel> getTaskById(String id);
  Future<TaskModel> createTask(Map<String, dynamic> data);
  Future<TaskModel> updateTask(String id, Map<String, dynamic> data);
  Future<void> deleteTask(String id);
  Future<List<TaskCompletionModel>> getCompletionsForTask(String taskId);
  Future<List<TaskModel>> getMyTasks(String userId);
  Future<List<TaskModel>> getTodayTasks(String userId);
  Future<TaskModel> getTaskByQrCode(String qrCode);
  Future<TaskCompletionModel> completeTask(Map<String, dynamic> data);
  Future<List<Map<String, String>>> getEmployees();
}

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  final SupabaseClient client;
  TaskRemoteDataSourceImpl(this.client);

  @override
  Future<List<TaskModel>> getAllTasks({String? statusFilter, String? assigneeFilter}) async {
    try {
      var q = client.from('tasks').select().eq('is_deleted', false);
      if (statusFilter != null) q = q.eq('status', statusFilter);
      if (assigneeFilter != null) q = q.eq('assigned_to', assigneeFilter);
      final data = await q.order('created_at', ascending: false);
      return (data as List).map((e) => TaskModel.fromJson(e)).toList();
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<TaskModel> getTaskById(String id) async {
    try {
      final data = await client.from('tasks').select().eq('id', id).single();
      return TaskModel.fromJson(data);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<TaskModel> createTask(Map<String, dynamic> data) async {
    try {
      final result = await client.from('tasks').insert(data).select().single();
      return TaskModel.fromJson(result);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<TaskModel> updateTask(String id, Map<String, dynamic> data) async {
    try {
      final result = await client.from('tasks').update(data).eq('id', id).select().single();
      return TaskModel.fromJson(result);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    try {
      await client.from('tasks').update({
        'is_deleted': true,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', id);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<List<TaskCompletionModel>> getCompletionsForTask(String taskId) async {
    try {
      final data = await client
          .from('task_completions')
          .select()
          .eq('task_id', taskId)
          .order('completed_at', ascending: false);
      return (data as List).map((e) => TaskCompletionModel.fromJson(e)).toList();
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<List<TaskModel>> getMyTasks(String userId) async {
    try {
      final data = await client
          .from('tasks')
          .select()
          .eq('assigned_to', userId)
          .eq('is_deleted', false)
          .order('created_at', ascending: false);
      return (data as List).map((e) => TaskModel.fromJson(e)).toList();
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<List<TaskModel>> getTodayTasks(String userId) async {
    try {
      final today = DateTime.now();
      final start = DateTime(today.year, today.month, today.day).toIso8601String();
      final end = DateTime(today.year, today.month, today.day, 23, 59, 59).toIso8601String();
      final data = await client
          .from('tasks')
          .select()
          .eq('assigned_to', userId)
          .eq('is_deleted', false)
          .gte('due_date', start)
          .lte('due_date', end);
      return (data as List).map((e) => TaskModel.fromJson(e)).toList();
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<TaskModel> getTaskByQrCode(String qrCode) async {
    try {
      final data = await client
          .from('tasks')
          .select()
          .eq('qr_code', qrCode)
          .eq('is_deleted', false)
          .single();
      return TaskModel.fromJson(data);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<TaskCompletionModel> completeTask(Map<String, dynamic> data) async {
    try {
      final result = await client.from('task_completions').insert(data).select().single();
      await client.from('tasks').update({
        'status': data['status'],
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', data['task_id']);
      return TaskCompletionModel.fromJson(result);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<List<Map<String, String>>> getEmployees() async {
    try {
      final data = await client
          .from('profiles')
          .select('id, full_name, email')
          .eq('role', 'employee');
      return (data as List)
          .map((e) => {
                'id': e['id'] as String,
                'name': e['full_name'] as String? ?? '',
                'email': e['email'] as String? ?? '',
              })
          .toList();
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
