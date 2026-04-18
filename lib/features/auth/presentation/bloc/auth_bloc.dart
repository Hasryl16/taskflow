import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/check_auth_usecase.dart';
import '../../domain/usecases/sign_in_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';
import '../../domain/usecases/sign_up_usecase.dart';
import '../../../../core/usecases/usecase.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInUseCase signIn;
  final SignUpUseCase signUp;
  final SignOutUseCase signOut;
  final CheckAuthUseCase checkAuth;

  AuthBloc({required this.signIn, required this.signUp, required this.signOut, required this.checkAuth})
      : super(AuthInitial()) {
    on<AuthCheckRequested>(_onCheck);
    on<AuthLoginRequested>(_onLogin);
    on<AuthRegisterRequested>(_onRegister);
    on<AuthLogoutRequested>(_onLogout);
  }

  Future<void> _onCheck(AuthCheckRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await checkAuth(NoParams());
    result.fold((f) => emit(AuthUnauthenticated()), (u) => u != null ? emit(AuthAuthenticated(u)) : emit(AuthUnauthenticated()));
  }

  Future<void> _onLogin(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await signIn(SignInParams(event.email, event.password));
    result.fold((f) => emit(AuthError(f.message)), (u) => emit(AuthAuthenticated(u)));
  }

  Future<void> _onRegister(AuthRegisterRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await signUp(SignUpParams(event.email, event.password, event.fullName, event.role));
    result.fold((f) => emit(AuthError(f.message)), (u) => emit(AuthAuthenticated(u)));
  }

  Future<void> _onLogout(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    await signOut(NoParams());
    emit(AuthUnauthenticated());
  }
}
