import 'package:equatable/equatable.dart';

abstract class EmployeeTaskEvent extends Equatable {
  const EmployeeTaskEvent();
  @override List<Object?> get props => [];
}

class LoadMyTasks extends EmployeeTaskEvent {
  final String userId;
  const LoadMyTasks(this.userId);
  @override List<Object?> get props => [userId];
}

class LoadTodayTasks extends EmployeeTaskEvent {
  final String userId;
  const LoadTodayTasks(this.userId);
  @override List<Object?> get props => [userId];
}

class CompleteTaskRequested extends EmployeeTaskEvent {
  final String taskId, completedBy, status;
  final List<String> photoUrls;
  final String? notes;
  const CompleteTaskRequested({required this.taskId, required this.completedBy, required this.status, required this.photoUrls, this.notes});
  @override List<Object?> get props => [taskId, completedBy, status];
}
