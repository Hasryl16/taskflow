import 'package:dartz/dartz.dart';
import '../../../../../core/errors/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../../entities/task_entity.dart';
import '../../repositories/task_repository.dart';

class UpdateTaskUseCase implements UseCase<TaskEntity, TaskEntity> {
  final TaskRepository repo;
  UpdateTaskUseCase(this.repo);
  @override
  Future<Either<Failure, TaskEntity>> call(TaskEntity task) => repo.updateTask(task);
}
