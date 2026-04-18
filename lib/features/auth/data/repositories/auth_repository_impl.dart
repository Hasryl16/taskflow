import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/connectivity_info.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;
  final AuthLocalDataSource local;
  final ConnectivityInfo connectivity;

  AuthRepositoryImpl({required this.remote, required this.local, required this.connectivity});

  @override
  Future<Either<Failure, UserEntity>> signIn(String email, String password) async {
    if (!await connectivity.isConnected) return const Left(NetworkFailure());
    try {
      final user = await remote.signIn(email, password);
      await local.cacheUser(user);
      return Right(user);
    } on AuthException catch (e) { return Left(AuthFailure(e.message)); }
    on ServerException catch (e) { return Left(ServerFailure(e.message)); }
  }

  @override
  Future<Either<Failure, UserEntity>> signUp(String email, String password, String fullName, String role) async {
    if (!await connectivity.isConnected) return const Left(NetworkFailure());
    try {
      final user = await remote.signUp(email, password, fullName, role);
      await local.cacheUser(user);
      return Right(user);
    } on AuthException catch (e) { return Left(AuthFailure(e.message)); }
    on ServerException catch (e) { return Left(ServerFailure(e.message)); }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try { await remote.signOut(); return const Right(null); }
    catch (e) { return Left(ServerFailure(e.toString())); }
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final remoteUser = await remote.getCurrentUser();
      if (remoteUser != null) { await local.cacheUser(remoteUser); return Right(remoteUser); }
      final cached = await local.getCachedUser();
      return Right(cached);
    } catch (_) {
      final cached = await local.getCachedUser();
      return Right(cached);
    }
  }

  @override
  Stream<UserEntity?> get authStateChanges => remote.authStateChanges;
}
