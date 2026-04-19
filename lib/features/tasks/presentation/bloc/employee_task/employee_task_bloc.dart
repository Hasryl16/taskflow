import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/task_entity.dart';
import '../../../domain/usecases/employee/complete_task_usecase.dart';
import '../../../domain/usecases/employee/get_my_tasks_usecase.dart';
import '../../../domain/usecases/employee/get_today_tasks_usecase.dart';
import 'employee_task_event.dart';
import 'employee_task_state.dart';

class EmployeeTaskBloc extends Bloc<EmployeeTaskEvent, EmployeeTaskState> {
  final GetMyTasksUseCase getMyTasks;
  final GetTodayTasksUseCase getTodayTasks;
  final CompleteTaskUseCase completeTask;

  EmployeeTaskBloc({required this.getMyTasks, required this.getTodayTasks, required this.completeTask})
      : super(const EmployeeTaskInitial()) {
    on<LoadMyTasks>(_onLoadMy);
    on<LoadTodayTasks>(_onLoadToday);
    on<CompleteTaskRequested>(_onComplete);
  }

  List<TaskEntity> _myTasks = [];
  List<TaskEntity> _todayTasks = [];

  Future<void> _onLoadMy(LoadMyTasks event, Emitter<EmployeeTaskState> emit) async {
    emit(const EmployeeTaskLoading());
    final result = await getMyTasks(event.userId);
    result.fold(
      (f) => emit(EmployeeTaskError(f.message)),
      (tasks) { _myTasks = tasks; emit(EmployeeTasksLoaded(myTasks: _myTasks, todayTasks: _todayTasks)); },
    );
  }

  Future<void> _onLoadToday(LoadTodayTasks event, Emitter<EmployeeTaskState> emit) async {
    final result = await getTodayTasks(event.userId);
    result.fold(
      (f) {},
      (tasks) { _todayTasks = tasks; emit(EmployeeTasksLoaded(myTasks: _myTasks, todayTasks: _todayTasks)); },
    );
  }

  Future<void> _onComplete(CompleteTaskRequested event, Emitter<EmployeeTaskState> emit) async {
    emit(const EmployeeTaskCompleting());
    final result = await completeTask(CompleteTaskParams(
      taskId: event.taskId, completedBy: event.completedBy,
      status: event.status, photoUrls: event.photoUrls, notes: event.notes,
    ));
    result.fold(
      (f) => emit(EmployeeTaskError(f.message)),
      (_) => emit(const EmployeeTaskCompleted('Task completed successfully!')),
    );
  }
}
