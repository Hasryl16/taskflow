import 'package:equatable/equatable.dart';

class TaskCompletionEntity extends Equatable {
  final String id;
  final String taskId;
  final String completedBy;
  final List<String> photoUrls;
  final String? notes;
  final String status; // success, failed
  final DateTime completedAt;

  const TaskCompletionEntity({
    required this.id,
    required this.taskId,
    required this.completedBy,
    required this.photoUrls,
    this.notes,
    required this.status,
    required this.completedAt,
  });

  @override
  List<Object?> get props => [id, taskId, completedBy, status];
}
