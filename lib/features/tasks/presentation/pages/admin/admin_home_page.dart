import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/di/injection_container.dart';
import '../../bloc/task_admin/task_admin_bloc.dart';
import '../../bloc/task_admin/task_admin_event.dart';
import '../../bloc/task_admin/task_admin_state.dart';
import 'task_list_page.dart';
import 'task_create_edit_page.dart';
import '../../../../dashboard/presentation/pages/admin_dashboard_page.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TaskAdminBloc>()
        ..add(const LoadAllTasks())
        ..add(const LoadEmployees()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('TaskFlow Admin'),
          actions: [
            BlocBuilder<TaskAdminBloc, TaskAdminState>(
              builder: (ctx, state) => IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () =>
                    ctx.read<TaskAdminBloc>().add(const LoadAllTasks()),
              ),
            ),
          ],
        ),
        body: IndexedStack(
          index: _tab,
          children: const [TaskListPage(), AdminDashboardPage()],
        ),
        floatingActionButton: _tab == 0
            ? BlocBuilder<TaskAdminBloc, TaskAdminState>(
                builder: (ctx, state) => FloatingActionButton(
                  onPressed: () async {
                    final employees =
                        state is TasksLoaded ? state.employees : <Map<String, String>>[];
                    await Navigator.push(
                      ctx,
                      MaterialPageRoute(
                        builder: (_) => BlocProvider.value(
                          value: ctx.read<TaskAdminBloc>(),
                          child: TaskCreateEditPage(employees: employees),
                        ),
                      ),
                    );
                  },
                  child: const Icon(Icons.add),
                ),
              )
            : null,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _tab,
          onTap: (i) => setState(() => _tab = i),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.task),
              label: 'Tasks',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart),
              label: 'Dashboard',
            ),
          ],
        ),
      ),
    );
  }
}
