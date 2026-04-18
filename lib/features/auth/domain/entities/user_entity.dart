import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String email;
  final String fullName;
  final String role; // 'admin' | 'employee'
  final String? department;
  final String? avatarUrl;

  const UserEntity({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.department,
    this.avatarUrl,
  });

  bool get isAdmin => role == 'admin';

  @override
  List<Object?> get props => [id, email, fullName, role, department, avatarUrl];
}
