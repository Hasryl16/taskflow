import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/injection_container.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/tasks/presentation/pages/admin/admin_home_page.dart';
import 'features/tasks/presentation/pages/employee/employee_home_page.dart';

class TaskFlowApp extends StatelessWidget {
  const TaskFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskFlow',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue), useMaterial3: true),
      home: BlocProvider(
        create: (_) => sl<AuthBloc>()..add(AuthCheckRequested()),
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (ctx, state) {
            if (state is AuthAuthenticated) {
              return state.user.isAdmin
                  ? const AdminHomePage()
                  : const EmployeeHomePage();
            }
            return const LoginPage();
          },
        ),
      ),
    );
  }
}
