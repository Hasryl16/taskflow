import '../../domain/entities/task_entity.dart';

class TaskModel extends TaskEntity {
  const TaskModel({
    required super.id,
    required super.name,
    super.description,
    required super.assignedTo,
    required super.createdBy,
    required super.status,
    required super.requiresPhoto,
    super.dueDate,
    required super.qrCode,
    required super.createdAt,
    required super.updatedAt,
    super.isDeleted,
  });

  factory TaskModel.fromJson(Map<String, dynamic> j) => TaskModel(
    id: j['id'],
    name: j['name'],
    description: j['description'],
    assignedTo: j['assigned_to'],
    createdBy: j['created_by'],
    status: j['status'] ?? 'pending',
    requiresPhoto: j['requires_photo'] ?? false,
    dueDate: j['due_date'] != null ? DateTime.parse(j['due_date']) : null,
    qrCode: j['qr_code'],
    createdAt: DateTime.parse(j['created_at']),
    updatedAt: DateTime.parse(j['updated_at']),
    isDeleted: j['is_deleted'] ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'assigned_to': assignedTo,
    'created_by': createdBy,
    'status': status,
    'requires_photo': requiresPhoto,
    'due_date': dueDate?.toIso8601String(),
    'qr_code': qrCode,
    'is_deleted': isDeleted,
  };

  factory TaskModel.fromLocalMap(Map<String, dynamic> m) => TaskModel(
    id: m['id'],
    name: m['name'],
    description: m['description'],
    assignedTo: m['assigned_to'],
    createdBy: m['created_by'] ?? '',
    status: m['status'] ?? 'pending',
    requiresPhoto: (m['requires_photo'] as int? ?? 0) == 1,
    dueDate: m['due_date'] != null
        ? DateTime.fromMillisecondsSinceEpoch(m['due_date'] as int)
        : null,
    qrCode: m['qr_code'] ?? '',
    createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int? ?? 0),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(m['updated_at'] as int? ?? 0),
    isDeleted: (m['is_deleted'] as int? ?? 0) == 1,
  );

  Map<String, dynamic> toLocalMap() => {
    'id': id,
    'name': name,
    'description': description,
    'assigned_to': assignedTo,
    'created_by': createdBy,
    'status': status,
    'requires_photo': requiresPhoto ? 1 : 0,
    'due_date': dueDate?.millisecondsSinceEpoch,
    'qr_code': qrCode,
    'created_at': createdAt.millisecondsSinceEpoch,
    'updated_at': updatedAt.millisecondsSinceEpoch,
    'local_updated_at': DateTime.now().millisecondsSinceEpoch,
    'is_deleted': isDeleted ? 1 : 0,
    'is_dirty': 0,
  };
}
