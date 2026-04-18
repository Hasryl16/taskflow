import 'package:equatable/equatable.dart';
import '../../../domain/entities/task_entity.dart';

abstract class TaskAdminState extends Equatable {
  const TaskAdminState();
  @override
  List<Object?> get props => [];
}

class TaskAdminInitial extends TaskAdminState {
  const TaskAdminInitial();
}

class TaskAdminLoading extends TaskAdminState {
  const TaskAdminLoading();
}

class TasksLoaded extends TaskAdminState {
  final List<TaskEntity> tasks;
  final List<Map<String, String>> employees;
  const TasksLoaded(this.tasks, {this.employees = const []});
  @override
  List<Object?> get props => [tasks, employees];
}

class TaskAdminOperationSuccess extends TaskAdminState {
  final String message;
  const TaskAdminOperationSuccess(this.message);
  @override
  List<Object?> get props => [message];
}

class TaskAdminError extends TaskAdminState {
  final String message;
  const TaskAdminError(this.message);
  @override
  List<Object?> get props => [message];
}
