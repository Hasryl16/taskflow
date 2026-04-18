import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.email,
    required super.fullName,
    required super.role,
    super.department,
    super.avatarUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'],
    email: json['email'],
    fullName: json['full_name'] ?? '',
    role: json['role'] ?? 'employee',
    department: json['department'],
    avatarUrl: json['avatar_url'],
  );

  factory UserModel.fromSupabaseUser(User user, Map<String, dynamic> profile) => UserModel(
    id: user.id,
    email: user.email ?? '',
    fullName: profile['full_name'] ?? user.userMetadata?['full_name'] ?? '',
    role: profile['role'] ?? 'employee',
    department: profile['department'],
    avatarUrl: profile['avatar_url'],
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'email': email, 'full_name': fullName,
    'role': role, 'department': department, 'avatar_url': avatarUrl,
  };

  Map<String, dynamic> toLocalMap() => {
    'id': id, 'email': email, 'full_name': fullName,
    'role': role, 'department': department, 'avatar_url': avatarUrl,
    'cached_at': DateTime.now().millisecondsSinceEpoch,
  };
}
