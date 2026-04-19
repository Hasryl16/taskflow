import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../domain/entities/task_entity.dart';
import '../../bloc/employee_task/employee_task_bloc.dart';
import '../../bloc/employee_task/employee_task_event.dart';
import '../../bloc/employee_task/employee_task_state.dart';

class TaskCompletionPage extends StatefulWidget {
  final TaskEntity task;
  const TaskCompletionPage({super.key, required this.task});
  @override State<TaskCompletionPage> createState() => _TaskCompletionPageState();
}

class _TaskCompletionPageState extends State<TaskCompletionPage> {
  final _notesCtrl = TextEditingController();
  final _picker = ImagePicker();
  String _status = 'success';
  final List<File> _photos = [];
  bool _uploading = false;

  @override
  void dispose() { _notesCtrl.dispose(); super.dispose(); }

  Future<void> _pickPhoto(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, maxWidth: 1080, imageQuality: 80);
    if (picked != null) setState(() => _photos.add(File(picked.path)));
  }

  Future<List<String>> _uploadPhotos() async {
    final client = Supabase.instance.client;
    final userId = client.auth.currentUser?.id ?? 'unknown';
    final urls = <String>[];
    for (final photo in _photos) {
      final path = '$userId/${widget.task.id}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      await client.storage.from(AppConstants.photosBucket).upload(path, photo);
      // Use signed URL (private bucket — no public URLs)
      final url = await client.storage.from(AppConstants.photosBucket).createSignedUrl(path, 60 * 60 * 24 * 7); // 7 days
      urls.add(url);
    }
    return urls;
  }

  Future<void> _submit() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;
    if (widget.task.requiresPhoto && _photos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Photo evidence is required'), backgroundColor: Colors.orange));
      return;
    }
    setState(() => _uploading = true);
    List<String> photoUrls = [];
    try {
      photoUrls = await _uploadPhotos();
    } catch (e) {
      setState(() => _uploading = false);
      if (widget.task.requiresPhoto) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Photo upload failed — required for this task'), backgroundColor: Colors.red));
        return; // Block submission if photo required
      }
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Photo upload failed, submitting without photos'), backgroundColor: Colors.orange));
    }
    if (!mounted) return;
    setState(() => _uploading = false);
    context.read<EmployeeTaskBloc>().add(CompleteTaskRequested(
      taskId: widget.task.id, completedBy: userId,
      status: _status, photoUrls: photoUrls,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    ));
    // Don't pop here — BlocListener in build() handles pop on success
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.task.name)),
      body: BlocListener<EmployeeTaskBloc, EmployeeTaskState>(
        listener: (ctx, state) {
          if (state is EmployeeTaskCompleted) {
            ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.green));
            Navigator.pop(ctx);
          }
          if (state is EmployeeTaskError) {
            ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.red));
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.task.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              if (widget.task.description != null) Text(widget.task.description!, style: const TextStyle(color: Colors.grey)),
              if (widget.task.requiresPhoto) const Chip(label: Text('Photo Required'), backgroundColor: Colors.orange, labelStyle: TextStyle(color: Colors.white)),
            ]))),
            const SizedBox(height: 16),
            const Text('Completion Status', style: TextStyle(fontWeight: FontWeight.bold)),
            Row(children: [
              Expanded(child: RadioListTile<String>(title: const Text('Success'), value: 'success', groupValue: _status, onChanged: (v) => setState(() => _status = v!))),
              Expanded(child: RadioListTile<String>(title: const Text('Failed'), value: 'failed', groupValue: _status, onChanged: (v) => setState(() => _status = v!))),
            ]),
            const SizedBox(height: 16),
            TextField(controller: _notesCtrl, decoration: const InputDecoration(labelText: 'Notes (optional)', border: OutlineInputBorder()), maxLines: 3),
            const SizedBox(height: 16),
            const Text('Photo Evidence', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(children: [
              ElevatedButton.icon(onPressed: () => _pickPhoto(ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text('Camera')),
              const SizedBox(width: 8),
              ElevatedButton.icon(onPressed: () => _pickPhoto(ImageSource.gallery), icon: const Icon(Icons.photo_library), label: const Text('Gallery')),
            ]),
            if (_photos.isNotEmpty) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _photos.length,
                  itemBuilder: (_, i) => Stack(children: [
                    Padding(padding: const EdgeInsets.only(right: 8), child: Image.file(_photos[i], width: 100, height: 100, fit: BoxFit.cover)),
                    Positioned(top: 0, right: 8, child: GestureDetector(onTap: () => setState(() => _photos.removeAt(i)), child: const CircleAvatar(radius: 10, backgroundColor: Colors.red, child: Icon(Icons.close, size: 12, color: Colors.white)))),
                  ]),
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: BlocBuilder<EmployeeTaskBloc, EmployeeTaskState>(
                builder: (ctx, state) => ElevatedButton(
                  onPressed: (state is EmployeeTaskCompleting || _uploading) ? null : _submit,
                  style: ElevatedButton.styleFrom(backgroundColor: _status == 'success' ? Colors.green : Colors.red),
                  child: (state is EmployeeTaskCompleting || _uploading) ? const CircularProgressIndicator(color: Colors.white) : Text('Mark as ${_status.toUpperCase()}', style: const TextStyle(color: Colors.white)),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
