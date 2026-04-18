import 'package:equatable/equatable.dart';

class TaskEntity extends Equatable {
  final String id;
  final String name;
  final String? description;
  final String assignedTo;
  final String createdBy;
  final String status; // pending, success, failed
  final bool requiresPhoto;
  final DateTime? dueDate;
  final String qrCode;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  const TaskEntity({
    required this.id,
    required this.name,
    this.description,
    required this.assignedTo,
    required this.createdBy,
    required this.status,
    required this.requiresPhoto,
    this.dueDate,
    required this.qrCode,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
  });

  @override
  List<Object?> get props => [id, name, status, assignedTo, qrCode];
}
