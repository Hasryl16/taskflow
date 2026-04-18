import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/admin/create_task_usecase.dart';
import '../../../domain/usecases/admin/delete_task_usecase.dart';
import '../../../domain/usecases/admin/get_all_tasks_usecase.dart';
import '../../../domain/usecases/admin/update_task_usecase.dart';
import '../../../domain/repositories/task_repository.dart';
import 'task_admin_event.dart';
import 'task_admin_state.dart';

class TaskAdminBloc extends Bloc<TaskAdminEvent, TaskAdminState> {
  final GetAllTasksUseCase getAllTasks;
  final CreateTaskUseCase createTask;
  final UpdateTaskUseCase updateTask;
  final DeleteTaskUseCase deleteTask;
  final TaskRepository taskRepo;

  TaskAdminBloc({
    required this.getAllTasks,
    required this.createTask,
    required this.updateTask,
    required this.deleteTask,
    required this.taskRepo,
  }) : super(const TaskAdminInitial()) {
    on<LoadAllTasks>(_onLoad);
    on<CreateTask>(_onCreate);
    on<UpdateTask>(_onUpdate);
    on<DeleteTask>(_onDelete);
    on<LoadEmployees>(_onLoadEmployees);
  }

  List<Map<String, String>> _employees = [];

  Future<void> _onLoad(LoadAllTasks event, Emitter<TaskAdminState> emit) async {
    emit(const TaskAdminLoading());
    final result = await getAllTasks(
      GetAllTasksParams(
        statusFilter: event.statusFilter,
        assigneeFilter: event.assigneeFilter,
      ),
    );
    result.fold(
      (f) => emit(TaskAdminError(f.message)),
      (tasks) => emit(TasksLoaded(tasks, employees: _employees)),
    );
  }

  Future<void> _onCreate(CreateTask event, Emitter<TaskAdminState> emit) async {
    final result = await createTask(event.task);
    result.fold(
      (f) => emit(TaskAdminError(f.message)),
      (_) {
        emit(const TaskAdminOperationSuccess('Task created'));
        add(const LoadAllTasks());
      },
    );
  }

  Future<void> _onUpdate(UpdateTask event, Emitter<TaskAdminState> emit) async {
    final result = await updateTask(event.task);
    result.fold(
      (f) => emit(TaskAdminError(f.message)),
      (_) {
        emit(const TaskAdminOperationSuccess('Task updated'));
        add(const LoadAllTasks());
      },
    );
  }

  Future<void> _onDelete(DeleteTask event, Emitter<TaskAdminState> emit) async {
    final result = await deleteTask(event.taskId);
    result.fold(
      (f) => emit(TaskAdminError(f.message)),
      (_) {
        emit(const TaskAdminOperationSuccess('Task deleted'));
        add(const LoadAllTasks());
      },
    );
  }

  Future<void> _onLoadEmployees(
    LoadEmployees event,
    Emitter<TaskAdminState> emit,
  ) async {
    final result = await taskRepo.getEmployees();
    result.fold(
      (_) {},
      (employees) {
        _employees = employees;
      },
    );
  }
}
