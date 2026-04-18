import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/connectivity_info.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/task_completion_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/local/task_local_datasource.dart';
import '../datasources/remote/task_remote_datasource.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource remote;
  final TaskLocalDataSource local;
  final ConnectivityInfo connectivity;

  TaskRepositoryImpl({
    required this.remote,
    required this.local,
    required this.connectivity,
  });

  @override
  Future<Either<Failure, List<TaskEntity>>> getAllTasks({
    String? statusFilter,
    String? assigneeFilter,
  }) async {
    try {
      if (await connectivity.isConnected) {
        final tasks = await remote.getAllTasks(
          statusFilter: statusFilter,
          assigneeFilter: assigneeFilter,
        );
        await local.cacheTasks(tasks);
        return Right(tasks);
      }
      final cached = await local.getCachedTasks();
      return Right(cached);
    } on ServerException catch (e) {
      try {
        return Right(await local.getCachedTasks());
      } catch (_) {
        return Left(ServerFailure(e.message));
      }
    }
  }

  @override
  Future<Either<Failure, TaskEntity>> getTaskById(String id) async {
    try {
      final task = await remote.getTaskById(id);
      return Right(task);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, TaskEntity>> createTask(TaskEntity task) async {
    if (!await connectivity.isConnected) return const Left(NetworkFailure());
    try {
      final qrCode = const Uuid().v4();
      final data = {
        'name': task.name,
        'description': task.description,
        'assigned_to': task.assignedTo,
        'created_by': task.createdBy,
        'status': 'pending',
        'requires_photo': task.requiresPhoto,
        'due_date': task.dueDate?.toIso8601String(),
        'qr_code': qrCode,
      };
      final created = await remote.createTask(data);
      await local.cacheTask(created);
      return Right(created);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, TaskEntity>> updateTask(TaskEntity task) async {
    if (!await connectivity.isConnected) return const Left(NetworkFailure());
    try {
      final data = {
        'name': task.name,
        'description': task.description,
        'assigned_to': task.assignedTo,
        'status': task.status,
        'requires_photo': task.requiresPhoto,
        'due_date': task.dueDate?.toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };
      final updated = await remote.updateTask(task.id, data);
      await local.cacheTask(updated);
      return Right(updated);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTask(String id) async {
    if (!await connectivity.isConnected) return const Left(NetworkFailure());
    try {
      await remote.deleteTask(id);
      await local.markDeleted(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<TaskCompletionEntity>>> getCompletionsForTask(
    String taskId,
  ) async {
    try {
      final completions = await remote.getCompletionsForTask(taskId);
      return Right(completions);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<TaskEntity>>> getMyTasks(String userId) async {
    try {
      if (await connectivity.isConnected) {
        final tasks = await remote.getMyTasks(userId);
        await local.cacheTasks(tasks);
        return Right(tasks);
      }
      return Right(await local.getCachedTasks());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<TaskEntity>>> getTodayTasks(String userId) async {
    try {
      if (await connectivity.isConnected) {
        return Right(await remote.getTodayTasks(userId));
      }
      final cached = await local.getCachedTasks();
      final today = DateTime.now();
      return Right(cached.where((t) {
        if (t.dueDate == null) return false;
        return t.dueDate!.year == today.year &&
            t.dueDate!.month == today.month &&
            t.dueDate!.day == today.day;
      }).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, TaskEntity>> getTaskByQrCode(String qrCode) async {
    try {
      final task = await remote.getTaskByQrCode(qrCode);
      return Right(task);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, TaskCompletionEntity>> completeTask({
    required String taskId,
    required String completedBy,
    required String status,
    required List<String> photoUrls,
    String? notes,
  }) async {
    if (!await connectivity.isConnected) return const Left(NetworkFailure());
    try {
      final data = {
        'id': const Uuid().v4(),
        'task_id': taskId,
        'completed_by': completedBy,
        'status': status,
        'photo_urls': photoUrls,
        'notes': notes,
      };
      final completion = await remote.completeTask(data);
      return Right(completion);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<Map<String, String>>>> getEmployees() async {
    try {
      return Right(await remote.getEmployees());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
