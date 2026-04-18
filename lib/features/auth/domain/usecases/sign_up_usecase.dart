import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class SignUpParams {
  final String email, password, fullName, role;
  const SignUpParams(this.email, this.password, this.fullName, this.role);
}

class SignUpUseCase implements UseCase<UserEntity, SignUpParams> {
  final AuthRepository repo;
  SignUpUseCase(this.repo);
  @override
  Future<Either<Failure, UserEntity>> call(SignUpParams p) =>
      repo.signUp(p.email, p.password, p.fullName, p.role);
}
