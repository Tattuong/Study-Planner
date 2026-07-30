import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../models/task.dart';
import '../../providers/task_provider.dart';

class TaskFormSheet {
  static Future<void> show(BuildContext context, {StudyTask? existing}) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: _TaskForm(existing: existing),
      ),
    );
  }
}

class _TaskForm extends StatefulWidget {
  final StudyTask? existing;

  const _TaskForm({this.existing});

  @override
  State<_TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<_TaskForm> {
  late final TextEditingController _title;
  late final TextEditingController _desc;
  late DateTime _dueDate;
  late TaskPriority _priority;
  bool _hasReminder = false;
  DateTime? _reminderAt;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.existing?.title ?? '');
    _desc = TextEditingController(text: widget.existing?.description ?? '');
    _dueDate = widget.existing?.dueDate ?? DateTime.now();
    _priority = widget.existing?.priority ?? TaskPriority.medium;
    _hasReminder = widget.existing?.hasReminder ?? false;
    _reminderAt = widget.existing?.reminderAt;
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _pickReminder() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_reminderAt ?? DateTime.now()),
    );
    if (time == null) return;
    setState(() {
      _reminderAt = DateTime(_dueDate.year, _dueDate.month, _dueDate.day, time.hour, time.minute);
      _hasReminder = true;
    });
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty) return;

    if (_hasReminder && _reminderAt == null) {
      await _pickReminder();
      if (_reminderAt == null) {
        setState(() => _hasReminder = false);
        return;
      }
    }

    final provider = context.read<TaskProvider>();
    if (widget.existing != null) {
      await provider.updateTask(widget.existing!.copyWith(
        title: _title.text.trim(),
        description: _desc.text.trim().isEmpty ? null : _desc.text.trim(),
        dueDate: _dueDate,
        priority: _priority,
        hasReminder: _hasReminder,
        reminderAt: _hasReminder ? _reminderAt : null,
      ));
    } else {
      await provider.addTask(
        title: _title.text.trim(),
        description: _desc.text.trim().isEmpty ? null : _desc.text.trim(),
        dueDate: _dueDate,
        priority: _priority,
        hasReminder: _hasReminder,
        reminderAt: _hasReminder ? _reminderAt : null,
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppStrings.t(context, widget.existing == null ? 'addTask' : 'editTask'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _title,
              decoration: InputDecoration(labelText: AppStrings.t(context, 'taskTitle')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _desc,
              decoration: InputDecoration(labelText: AppStrings.t(context, 'taskDescription')),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(AppStrings.t(context, 'dueDate')),
              subtitle: Text('${_dueDate.day}/${_dueDate.month}/${_dueDate.year}'),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDate,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(AppStrings.t(context, 'enableReminder')),
              value: _hasReminder,
              onChanged: (v) async {
                if (v) {
                  await _pickReminder();
                } else {
                  setState(() {
                    _hasReminder = false;
                    _reminderAt = null;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (widget.existing != null)
                  TextButton(
                    onPressed: () async {
                      await context.read<TaskProvider>().deleteTask(widget.existing!.id);
                      if (mounted) Navigator.pop(context);
                    },
                    child: Text(AppStrings.t(context, 'delete')),
                  ),
                const Spacer(),
                TextButton(onPressed: () => Navigator.pop(context), child: Text(AppStrings.t(context, 'cancel'))),
                FilledButton(onPressed: _save, child: Text(AppStrings.t(context, 'save'))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
