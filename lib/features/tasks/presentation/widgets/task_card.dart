import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/task_entity.dart';

class TaskCard extends StatelessWidget {
  final TaskEntity task;
  final VoidCallback onTap;
  const TaskCard({super.key, required this.task, required this.onTap});

  Color _statusColor() {
    return switch (task.status) {
      'success' => Colors.green,
      'failed' => Colors.red,
      _ => Colors.orange,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: _statusColor(),
          child: Icon(
            task.status == 'success'
                ? Icons.check
                : task.status == 'failed'
                    ? Icons.close
                    : Icons.pending,
            color: Colors.white,
            size: 16,
          ),
        ),
        title: Text(
          task.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: task.dueDate != null
            ? Text('Due: ${DateFormat.yMMMd().format(task.dueDate!)}')
            : null,
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _statusColor().withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            task.status,
            style: TextStyle(color: _statusColor(), fontSize: 12),
          ),
        ),
      ),
    );
  }
}
