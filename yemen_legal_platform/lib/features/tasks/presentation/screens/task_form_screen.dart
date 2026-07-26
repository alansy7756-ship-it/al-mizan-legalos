import '../../../../shared/widgets/common/app_home_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../data/models/task_models.dart';
import '../providers/tasks_provider.dart';

class TaskFormScreen extends StatefulWidget {
  final TaskModel? taskItem;

  const TaskFormScreen({super.key, this.taskItem});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  TaskPriority _priority = TaskPriority.medium;
  DateTime? _dueDate;
  bool _isSubmitting = false;

  bool get _isEditing => widget.taskItem != null;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.taskItem?.titleAr ?? '');
    _descCtrl = TextEditingController(text: widget.taskItem?.descriptionAr ?? '');
    _priority = widget.taskItem?.priority ?? TaskPriority.medium;
    _dueDate = widget.taskItem?.dueDate;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final task = TaskModel(
      id: widget.taskItem?.id ?? 0,
      titleAr: _titleCtrl.text.trim(),
      descriptionAr: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      priority: _priority,
      dueDate: _dueDate,
      status: TaskStatus.todo,
      createdAt: DateTime.now(),
    );

    final provider = context.read<TasksProvider>();
    bool success;

    if (_isEditing) {
      success = await provider.updateTask(widget.taskItem!.id, task);
    } else {
      success = await provider.createTask(task);
    }

    setState(() => _isSubmitting = false);

    if (success && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), actions: [const AppHomeButton()], title: Text(_isEditing ? 'تعديل المهمة' : 'إضافة مهمة')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleCtrl,
                textDirection: TextDirection.rtl,
                decoration: InputDecoration(
                  labelText: 'العنوان *',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? context.l10n.validationRequired : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descCtrl,
                textDirection: TextDirection.rtl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: context.l10n.commonDescription,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TaskPriority>(
                value: _priority,
                decoration: InputDecoration(
                  labelText: 'الأولوية',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: const [
                  DropdownMenuItem(value: TaskPriority.low, child: Text('منخفضة')),
                  DropdownMenuItem(value: TaskPriority.medium, child: Text('متوسطة')),
                  DropdownMenuItem(value: TaskPriority.high, child: Text('عالية')),
                  DropdownMenuItem(value: TaskPriority.urgent, child: Text('عاجلة')),
                ],
                onChanged: (v) => setState(() => _priority = v ?? TaskPriority.medium),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _dueDate ?? DateTime.now().add(const Duration(days: 7)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) setState(() => _dueDate = date);
                },
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'تاريخ الاستحقاق',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    suffixIcon: const Icon(Icons.calendar_today_rounded),
                  ),
                  child: Text(
                    _dueDate != null
                        ? '${_dueDate!.year}/${_dueDate!.month.toString().padLeft(2, '0')}/${_dueDate!.day.toString().padLeft(2, '0')}'
                        : 'اختر تاريخاً',
                    textDirection: TextDirection.rtl,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(_isEditing ? context.l10n.commonSave : 'إضافة مهمة'),
                ),
              ),
              if (context.watch<TasksProvider>().error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(context.read<TasksProvider>().error!, style: const TextStyle(color: Colors.red)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}


