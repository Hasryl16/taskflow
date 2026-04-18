import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class SignInParams { final String email, password; const SignInParams(this.email, this.password); }

class SignInUseCase implements UseCase<UserEntity, SignInParams> {
  final AuthRepository repo;
  SignInUseCase(this.repo);
  @override
  Future<Either<Failure, UserEntity>> call(SignInParams p) => repo.signIn(p.email, p.password);
}
