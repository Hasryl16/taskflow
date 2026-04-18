import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/task_admin/task_admin_bloc.dart';
import '../../bloc/task_admin/task_admin_event.dart';
import '../../bloc/task_admin/task_admin_state.dart';
import '../../widgets/task_card.dart';
import 'task_detail_page.dart';

class TaskListPage extends StatelessWidget {
  const TaskListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TaskAdminBloc, TaskAdminState>(
      listener: (ctx, state) {
        if (state is TaskAdminError) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
        if (state is TaskAdminOperationSuccess) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      builder: (ctx, state) {
        if (state is TaskAdminLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is TasksLoaded) {
          if (state.tasks.isEmpty) {
            return const Center(
              child: Text('No tasks yet. Tap + to create one.'),
            );
          }
          return Column(
            children: [
              _FilterBar(employees: state.employees),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: state.tasks.length,
                  itemBuilder: (_, i) => TaskCard(
                    task: state.tasks[i],
                    onTap: () => Navigator.push(
                      ctx,
                      MaterialPageRoute(
                        builder: (_) => BlocProvider.value(
                          value: ctx.read<TaskAdminBloc>(),
                          child: TaskDetailPage(task: state.tasks[i]),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        }
        return const Center(child: Text('Pull to refresh'));
      },
    );
  }
}

class _FilterBar extends StatefulWidget {
  final List<Map<String, String>> employees;
  const _FilterBar({required this.employees});

  @override
  State<_FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<_FilterBar> {
  String? _status, _assignee;

  void _apply() {
    context.read<TaskAdminBloc>().add(
          LoadAllTasks(statusFilter: _status, assigneeFilter: _assignee),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: DropdownButton<String?>(
              value: _status,
              hint: const Text('All statuses'),
              isExpanded: true,
              items: [
                const DropdownMenuItem(value: null, child: Text('All')),
                ...['pending', 'success', 'failed'].map(
                  (s) => DropdownMenuItem(value: s, child: Text(s)),
                ),
              ],
              onChanged: (v) {
                setState(() => _status = v);
                _apply();
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButton<String?>(
              value: _assignee,
              hint: const Text('All employees'),
              isExpanded: true,
              items: [
                const DropdownMenuItem(value: null, child: Text('All')),
                ...widget.employees.map(
                  (e) => DropdownMenuItem(
                    value: e['id'],
                    child: Text(e['name'] ?? ''),
                  ),
                ),
              ],
              onChanged: (v) {
                setState(() => _assignee = v);
                _apply();
              },
            ),
          ),
        ],
      ),
    );
  }
}
