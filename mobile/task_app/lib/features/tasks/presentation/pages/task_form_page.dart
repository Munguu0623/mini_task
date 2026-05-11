import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../data/models/task_model.dart';
import '../../providers/task_provider.dart';

class _GradientAppBar extends StatelessWidget {
  final String title;
  final VoidCallback onClose;

  const _GradientAppBar({required this.title, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Container(
      padding: EdgeInsets.only(top: topPadding),
      decoration: const BoxDecoration(gradient: AppColors.brandGradient),
      child: SizedBox(
        height: kToolbarHeight,
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: onClose,
            ),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TaskFormPage extends StatefulWidget {
  final TaskModel? task;

  const TaskFormPage({super.key, this.task});

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _dueDateCtrl = TextEditingController();

  TaskStatus _status = TaskStatus.pending;
  DateTime? _selectedDate;
  bool _isDirty = false;

  bool get _isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final t = widget.task!;
      _titleCtrl.text = t.title;
      _descCtrl.text = t.description ?? '';
      _status = t.status;
      _selectedDate = DateFormatter.tryParse(t.dueDate);
      if (_selectedDate != null) {
        _dueDateCtrl.text = DateFormatter.formatDisplay(t.dueDate);
      }
    }
    _titleCtrl.addListener(_markDirty);
    _descCtrl.addListener(_markDirty);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _dueDateCtrl.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_isDirty) setState(() => _isDirty = true);
  }

  Future<bool> _confirmDiscard() async {
    if (!_isDirty) return true;
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Өөрчлөлтийг цуцлах уу?'),
            content: const Text('Өөрчлөлтүүд хадгалагдахгүй.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Үргэлжлүүлэх'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                child: const Text('Цуцлах'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dueDateCtrl.text = DateFormatter.formatDisplay(
          DateFormatter.formatForApi(picked),
        );
        _isDirty = true;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    HapticFeedback.lightImpact();

    final data = {
      'title': _titleCtrl.text.trim(),
      'description': _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      'status': _status.toApiString(),
      'due_date': _selectedDate != null
          ? DateFormatter.formatForApi(_selectedDate!)
          : null,
    };

    final provider = context.read<TaskProvider>();
    TaskModel? result;

    if (_isEdit) {
      result = await provider.updateTask(widget.task!.id, data);
    } else {
      result = await provider.createTask(data);
    }

    if (!mounted) return;

    if (result != null) {
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Даалгавар хадгалахад алдаа гарлаа.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting =
        context.select<TaskProvider, bool>((p) => p.isSubmitting);

    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) {
          final ok = await _confirmDiscard();
          if (ok && context.mounted) context.pop();
        }
      },
      child: Scaffold(
        body: Form(
          key: _formKey,
          child: Column(
            children: [
              _GradientAppBar(
                title: _isEdit ? 'Даалгавар засах' : 'Шинэ даалгавар',
                onClose: () async {
                  final ok = await _confirmDiscard();
                  if (ok && context.mounted) context.pop();
                },
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: AppConstants.screenPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        label: 'Гарчиг',
                        controller: _titleCtrl,
                        validator: Validators.title,
                        enabled: !isSubmitting,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Тайлбар (заавал биш)',
                        controller: _descCtrl,
                        maxLines: 4,
                        keyboardType: TextInputType.multiline,
                        enabled: !isSubmitting,
                        textInputAction: TextInputAction.newline,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<TaskStatus>(
                        initialValue: _status,
                        decoration: const InputDecoration(labelText: 'Төлөв'),
                        items: TaskStatus.values
                            .map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s.label),
                                ))
                            .toList(),
                        onChanged: isSubmitting
                            ? null
                            : (v) => setState(() {
                                  _status = v!;
                                  _isDirty = true;
                                }),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Дуусах огноо (заавал биш)',
                        controller: _dueDateCtrl,
                        readOnly: true,
                        enabled: !isSubmitting,
                        suffixIcon: IconButton(
                          icon: const Icon(
                            Icons.calendar_today_outlined,
                            color: AppColors.primary,
                          ),
                          onPressed: isSubmitting ? null : _pickDate,
                        ),
                      ),
                      if (_selectedDate != null)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => setState(() {
                              _selectedDate = null;
                              _dueDateCtrl.clear();
                              _isDirty = true;
                            }),
                            child: const Text('Огноо арилгах'),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: AppConstants.screenPadding,
                child: SafeArea(
                  child: AppButton(
                    label: _isEdit ? 'Хадгалах' : 'Хадгалах',
                    onPressed: _submit,
                    isLoading: isSubmitting,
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
