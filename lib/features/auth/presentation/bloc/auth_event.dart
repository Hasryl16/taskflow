import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  @override List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}
class AuthLoginRequested extends AuthEvent {
  final String email, password;
  AuthLoginRequested(this.email, this.password);
  @override List<Object?> get props => [email, password];
}
class AuthRegisterRequested extends AuthEvent {
  final String email, password, fullName, role;
  AuthRegisterRequested(this.email, this.password, this.fullName, this.role);
  @override List<Object?> get props => [email, password, fullName, role];
}
class AuthLogoutRequested extends AuthEvent {}
