import 'package:equatable/equatable.dart';
import '../../../domain/entities/task_entity.dart';

abstract class TaskAdminEvent extends Equatable {
  const TaskAdminEvent();
  @override
  List<Object?> get props => [];
}

class LoadAllTasks extends TaskAdminEvent {
  final String? statusFilter, assigneeFilter;
  const LoadAllTasks({this.statusFilter, this.assigneeFilter});
  @override
  List<Object?> get props => [statusFilter, assigneeFilter];
}

class CreateTask extends TaskAdminEvent {
  final TaskEntity task;
  const CreateTask(this.task);
  @override
  List<Object?> get props => [task];
}

class UpdateTask extends TaskAdminEvent {
  final TaskEntity task;
  const UpdateTask(this.task);
  @override
  List<Object?> get props => [task];
}

class DeleteTask extends TaskAdminEvent {
  final String taskId;
  const DeleteTask(this.taskId);
  @override
  List<Object?> get props => [taskId];
}

class LoadEmployees extends TaskAdminEvent {
  const LoadEmployees();
}
