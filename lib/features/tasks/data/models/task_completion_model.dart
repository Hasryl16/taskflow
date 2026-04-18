import '../../domain/entities/task_completion_entity.dart';

class TaskCompletionModel extends TaskCompletionEntity {
  const TaskCompletionModel({
    required super.id,
    required super.taskId,
    required super.completedBy,
    required super.photoUrls,
    super.notes,
    required super.status,
    required super.completedAt,
  });

  factory TaskCompletionModel.fromJson(Map<String, dynamic> j) => TaskCompletionModel(
    id: j['id'],
    taskId: j['task_id'],
    completedBy: j['completed_by'],
    photoUrls: List<String>.from(j['photo_urls'] ?? []),
    notes: j['notes'],
    status: j['status'],
    completedAt: DateTime.parse(j['completed_at']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'task_id': taskId,
    'completed_by': completedBy,
    'photo_urls': photoUrls,
    'notes': notes,
    'status': status,
  };
}
