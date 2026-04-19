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
  final String email, password, fullName;
  AuthRegisterRequested(this.email, this.password, this.fullName);
  @override List<Object?> get props => [email, password, fullName];
}
class AuthLogoutRequested extends AuthEvent {}
