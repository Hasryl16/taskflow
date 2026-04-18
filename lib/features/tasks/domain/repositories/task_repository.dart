import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/task_entity.dart';
import '../entities/task_completion_entity.dart';

abstract class TaskRepository {
  // Admin
  Future<Either<Failure, List<TaskEntity>>> getAllTasks({String? statusFilter, String? assigneeFilter});
  Future<Either<Failure, TaskEntity>> getTaskById(String id);
  Future<Either<Failure, TaskEntity>> createTask(TaskEntity task);
  Future<Either<Failure, TaskEntity>> updateTask(TaskEntity task);
  Future<Either<Failure, void>> deleteTask(String id);
  Future<Either<Failure, List<TaskCompletionEntity>>> getCompletionsForTask(String taskId);

  // Employee
  Future<Either<Failure, List<TaskEntity>>> getMyTasks(String userId);
  Future<Either<Failure, List<TaskEntity>>> getTodayTasks(String userId);
  Future<Either<Failure, TaskEntity>> getTaskByQrCode(String qrCode);
  Future<Either<Failure, TaskCompletionEntity>> completeTask({
    required String taskId,
    required String completedBy,
    required String status,
    required List<String> photoUrls,
    String? notes,
  });

  // Employees list (for admin dropdown)
  Future<Either<Failure, List<Map<String, String>>>> getEmployees();
}
