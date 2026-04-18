import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class CheckAuthUseCase implements UseCase<UserEntity?, NoParams> {
  final AuthRepository repo;
  CheckAuthUseCase(this.repo);
  @override
  Future<Either<Failure, UserEntity?>> call(NoParams p) => repo.getCurrentUser();
}
