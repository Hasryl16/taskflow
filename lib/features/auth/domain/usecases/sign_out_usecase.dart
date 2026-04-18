import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class SignOutUseCase implements UseCase<void, NoParams> {
  final AuthRepository repo;
  SignOutUseCase(this.repo);
  @override
  Future<Either<Failure, void>> call(NoParams p) => repo.signOut();
}
