import 'package:dartz/dartz.dart';
import '../../../../../core/errors/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../../entities/task_entity.dart';
import '../../repositories/task_repository.dart';

class GetAllTasksParams {
  final String? statusFilter, assigneeFilter;
  const GetAllTasksParams({this.statusFilter, this.assigneeFilter});
}

class GetAllTasksUseCase implements UseCase<List<TaskEntity>, GetAllTasksParams> {
  final TaskRepository repo;
  GetAllTasksUseCase(this.repo);
  @override
  Future<Either<Failure, List<TaskEntity>>> call(GetAllTasksParams p) =>
      repo.getAllTasks(statusFilter: p.statusFilter, assigneeFilter: p.assigneeFilter);
}
