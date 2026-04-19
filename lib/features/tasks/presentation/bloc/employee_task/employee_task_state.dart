import 'package:equatable/equatable.dart';
import '../../../domain/entities/task_entity.dart';

abstract class EmployeeTaskState extends Equatable {
  const EmployeeTaskState();
  @override List<Object?> get props => [];
}

class EmployeeTaskInitial extends EmployeeTaskState {
  const EmployeeTaskInitial();
}

class EmployeeTaskLoading extends EmployeeTaskState {
  const EmployeeTaskLoading();
}

class EmployeeTasksLoaded extends EmployeeTaskState {
  final List<TaskEntity> myTasks;
  final List<TaskEntity> todayTasks;
  const EmployeeTasksLoaded({required this.myTasks, required this.todayTasks});
  @override List<Object?> get props => [myTasks, todayTasks];
}

class EmployeeTaskCompleting extends EmployeeTaskState {
  const EmployeeTaskCompleting();
}

class EmployeeTaskCompleted extends EmployeeTaskState {
  final String message;
  const EmployeeTaskCompleted(this.message);
  @override List<Object?> get props => [message];
}

class EmployeeTaskError extends EmployeeTaskState {
  final String message;
  const EmployeeTaskError(this.message);
  @override List<Object?> get props => [message];
}
