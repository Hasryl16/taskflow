import 'package:dartz/dartz.dart';
import '../../../../../core/errors/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../../repositories/task_repository.dart';

class DeleteTaskUseCase implements UseCase<void, String> {
  final TaskRepository repo;
  DeleteTaskUseCase(this.repo);
  @override
  Future<Either<Failure, void>> call(String id) => repo.deleteTask(id);
}
