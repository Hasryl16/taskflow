import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/check_auth_usecase.dart';
import '../../features/auth/domain/usecases/sign_in_usecase.dart';
import '../../features/auth/domain/usecases/sign_out_usecase.dart';
import '../../features/auth/domain/usecases/sign_up_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/tasks/data/datasources/local/task_local_datasource.dart';
import '../../features/tasks/data/datasources/remote/task_remote_datasource.dart';
import '../../features/tasks/data/repositories/task_repository_impl.dart';
import '../../features/tasks/domain/repositories/task_repository.dart';
import '../../features/tasks/domain/usecases/admin/create_task_usecase.dart';
import '../../features/tasks/domain/usecases/admin/delete_task_usecase.dart';
import '../../features/tasks/domain/usecases/admin/get_all_tasks_usecase.dart';
import '../../features/tasks/domain/usecases/admin/update_task_usecase.dart';
import '../../features/tasks/domain/usecases/employee/get_my_tasks_usecase.dart';
import '../../features/tasks/domain/usecases/employee/get_today_tasks_usecase.dart';
import '../../features/tasks/domain/usecases/employee/complete_task_usecase.dart';
import '../../features/tasks/presentation/bloc/task_admin/task_admin_bloc.dart';
import '../../features/tasks/presentation/bloc/employee_task/employee_task_bloc.dart';
import '../../features/qr/presentation/bloc/qr_scan_bloc.dart';
import '../../features/sync/presentation/bloc/sync_bloc.dart';
import '../network/connectivity_info.dart';
import '../network/sync_manager.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  // External
  sl.registerLazySingleton(() => Supabase.instance.client);
  sl.registerLazySingleton(() => Connectivity());
  sl.registerLazySingleton<ConnectivityInfo>(() => ConnectivityInfoImpl(sl()));
  sl.registerLazySingleton(() => SyncManager(sl()));

  // Auth
  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<AuthLocalDataSource>(() => AuthLocalDataSourceImpl());
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(remote: sl(), local: sl(), connectivity: sl()));
  sl.registerLazySingleton(() => SignInUseCase(sl()));
  sl.registerLazySingleton(() => SignUpUseCase(sl()));
  sl.registerLazySingleton(() => SignOutUseCase(sl()));
  sl.registerLazySingleton(() => CheckAuthUseCase(sl()));
  sl.registerFactory(() => AuthBloc(signIn: sl(), signUp: sl(), signOut: sl(), checkAuth: sl()));

  // Tasks
  sl.registerLazySingleton<TaskRemoteDataSource>(() => TaskRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<TaskLocalDataSource>(() => TaskLocalDataSourceImpl());
  sl.registerLazySingleton<TaskRepository>(() => TaskRepositoryImpl(remote: sl(), local: sl(), connectivity: sl()));
  sl.registerLazySingleton(() => GetAllTasksUseCase(sl()));
  sl.registerLazySingleton(() => CreateTaskUseCase(sl()));
  sl.registerLazySingleton(() => UpdateTaskUseCase(sl()));
  sl.registerLazySingleton(() => DeleteTaskUseCase(sl()));
  sl.registerLazySingleton(() => GetMyTasksUseCase(sl()));
  sl.registerLazySingleton(() => GetTodayTasksUseCase(sl()));
  sl.registerLazySingleton(() => CompleteTaskUseCase(sl()));
  sl.registerFactory(() => TaskAdminBloc(getAllTasks: sl(), createTask: sl(), updateTask: sl(), deleteTask: sl(), taskRepo: sl()));
  sl.registerFactory(() => EmployeeTaskBloc(getMyTasks: sl(), getTodayTasks: sl(), completeTask: sl()));
  sl.registerFactory(() => QRScanBloc(sl()));
  sl.registerFactory(() => SyncBloc(sl()));
}
