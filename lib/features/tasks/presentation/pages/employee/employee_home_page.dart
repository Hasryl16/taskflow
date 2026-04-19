import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../../core/di/injection_container.dart';
import '../../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../auth/presentation/bloc/auth_event.dart';
import '../../bloc/employee_task/employee_task_bloc.dart';
import '../../bloc/employee_task/employee_task_event.dart';
import '../../bloc/employee_task/employee_task_state.dart';
import '../../widgets/task_card.dart';
import '../../../domain/entities/task_entity.dart';
import 'qr_scanner_page.dart';

class EmployeeHomePage extends StatelessWidget {
  const EmployeeHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
    return BlocProvider(
      create: (_) => sl<EmployeeTaskBloc>()
        ..add(LoadMyTasks(userId))
        ..add(LoadTodayTasks(userId)),
      child: _EmployeeHomeView(userId: userId),
    );
  }
}

class _EmployeeHomeView extends StatefulWidget {
  final String userId;
  const _EmployeeHomeView({required this.userId});
  @override State<_EmployeeHomeView> createState() => _EmployeeHomeViewState();
}

class _EmployeeHomeViewState extends State<_EmployeeHomeView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: () {
            context.read<EmployeeTaskBloc>()
              ..add(LoadMyTasks(widget.userId))
              ..add(LoadTodayTasks(widget.userId));
          }),
          IconButton(icon: const Icon(Icons.logout), onPressed: () => context.read<AuthBloc>().add(AuthLogoutRequested())),
        ],
      ),
      body: BlocConsumer<EmployeeTaskBloc, EmployeeTaskState>(
        listener: (ctx, state) {
          if (state is EmployeeTaskError) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.red));
          if (state is EmployeeTaskCompleted) {
            ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.green));
            ctx.read<EmployeeTaskBloc>().add(LoadMyTasks(widget.userId));
          }
        },
        builder: (ctx, state) {
          if (state is EmployeeTaskLoading) return const Center(child: CircularProgressIndicator());
          final myTasks = state is EmployeeTasksLoaded ? state.myTasks : <TaskEntity>[];
          final todayTasks = state is EmployeeTasksLoaded ? state.todayTasks : <TaskEntity>[];

          return IndexedStack(index: _tab, children: [
            // Today tab
            todayTasks.isEmpty
                ? const Center(child: Text('No tasks due today'))
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: todayTasks.length,
                    itemBuilder: (_, i) => TaskCard(task: todayTasks[i], onTap: () {}),
                  ),
            // All tasks tab
            myTasks.isEmpty
                ? const Center(child: Text('No tasks assigned'))
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: myTasks.length,
                    itemBuilder: (_, i) => TaskCard(task: myTasks[i], onTap: () {}),
                  ),
            // Stats tab
            _StatsView(tasks: myTasks),
          ]);
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.today), label: 'Today'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'All Tasks'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Stats'),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BlocProvider.value(value: context.read<EmployeeTaskBloc>(), child: const QRScannerPage()))),
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('Scan QR'),
      ),
    );
  }
}

class _StatsView extends StatelessWidget {
  final List<TaskEntity> tasks;
  const _StatsView({required this.tasks});

  @override
  Widget build(BuildContext context) {
    final total = tasks.length;
    final success = tasks.where((t) => t.status == 'success').length;
    final pending = tasks.where((t) => t.status == 'pending').length;
    final rate = total > 0 ? (success / total * 100).toStringAsFixed(0) : '0';

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        const Text('My Stats', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        Row(children: [
          _StatCard('Total', '$total', Colors.blue),
          _StatCard('Completed', '$success', Colors.green),
          _StatCard('Pending', '$pending', Colors.orange),
        ]),
        const SizedBox(height: 24),
        CircleAvatar(
          radius: 60,
          backgroundColor: Colors.green.shade100,
          child: Text('$rate%', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green)),
        ),
        const SizedBox(height: 8),
        const Text('Completion Rate'),
      ]),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value; final Color color;
  const _StatCard(this.label, this.value, this.color);
  @override
  Widget build(BuildContext context) => Expanded(child: Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
    Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
    Text(label, style: const TextStyle(fontSize: 12)),
  ]))));
}
