import 'package:dartz/dartz.dart';
import '../../../../../core/errors/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../../entities/task_entity.dart';
import '../../repositories/task_repository.dart';

class GetTodayTasksUseCase implements UseCase<List<TaskEntity>, String> {
  final TaskRepository repo;
  GetTodayTasksUseCase(this.repo);
  @override
  Future<Either<Failure, List<TaskEntity>>> call(String userId) => repo.getTodayTasks(userId);
}
