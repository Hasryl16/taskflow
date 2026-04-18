import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../domain/entities/task_entity.dart';
import '../../bloc/task_admin/task_admin_bloc.dart';
import '../../bloc/task_admin/task_admin_event.dart';

class TaskCreateEditPage extends StatefulWidget {
  final TaskEntity? task;
  final List<Map<String, String>> employees;
  const TaskCreateEditPage({super.key, this.task, required this.employees});

  @override
  State<TaskCreateEditPage> createState() => _TaskCreateEditPageState();
}

class _TaskCreateEditPageState extends State<TaskCreateEditPage> {
  final _formKey = GlobalKey<FormState>();
  late final _nameCtrl = TextEditingController(text: widget.task?.name);
  late final _descCtrl = TextEditingController(text: widget.task?.description);
  String? _assignedTo;
  String _status = 'pending';
  bool _requiresPhoto = false;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      _assignedTo = widget.task!.assignedTo;
      _status = widget.task!.status;
      _requiresPhoto = widget.task!.requiresPhoto;
      _dueDate = widget.task!.dueDate;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_assignedTo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select an employee')),
      );
      return;
    }
    final task = TaskEntity(
      id: widget.task?.id ?? '',
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      assignedTo: _assignedTo!,
      createdBy: widget.task?.createdBy ?? '',
      status: _status,
      requiresPhoto: _requiresPhoto,
      dueDate: _dueDate,
      qrCode: widget.task?.qrCode ?? '',
      createdAt: widget.task?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );
    if (widget.task == null) {
      context.read<TaskAdminBloc>().add(CreateTask(task));
    } else {
      context.read<TaskAdminBloc>().add(UpdateTask(task));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'Create Task' : 'Edit Task'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Task Name *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isNotEmpty ? null : 'Required',
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _assignedTo,
                decoration: const InputDecoration(
                  labelText: 'Assign To *',
                  border: OutlineInputBorder(),
                ),
                items: widget.employees
                    .map((e) => DropdownMenuItem(
                          value: e['id'],
                          child: Text(e['name'] ?? ''),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _assignedTo = v),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: ['pending', 'success', 'failed']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => _status = v!),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Requires Photo'),
                value: _requiresPhoto,
                onChanged: (v) => setState(() => _requiresPhoto = v),
              ),
              ListTile(
                title: Text(
                  _dueDate == null
                      ? 'No due date set'
                      : 'Due: ${DateFormat.yMMMd().add_jm().format(_dueDate!)}',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().add(const Duration(days: 1)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) setState(() => _dueDate = picked);
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: Text(
                    widget.task == null ? 'Create Task' : 'Update Task',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
