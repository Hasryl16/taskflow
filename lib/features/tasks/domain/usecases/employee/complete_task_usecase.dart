import 'package:dartz/dartz.dart';
import '../../../../../core/errors/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../../entities/task_completion_entity.dart';
import '../../repositories/task_repository.dart';

class CompleteTaskParams {
  final String taskId, completedBy, status;
  final List<String> photoUrls;
  final String? notes;
  const CompleteTaskParams({
    required this.taskId,
    required this.completedBy,
    required this.status,
    required this.photoUrls,
    this.notes,
  });
}

class CompleteTaskUseCase implements UseCase<TaskCompletionEntity, CompleteTaskParams> {
  final TaskRepository repo;
  CompleteTaskUseCase(this.repo);
  @override
  Future<Either<Failure, TaskCompletionEntity>> call(CompleteTaskParams p) =>
      repo.completeTask(
        taskId: p.taskId,
        completedBy: p.completedBy,
        status: p.status,
        photoUrls: p.photoUrls,
        notes: p.notes,
      );
}
