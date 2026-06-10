import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/task_entity.dart';
import '../cubit/task_cubit.dart';
import '../theme/app_theme.dart';

class TaskFormScreen extends StatefulWidget {
  final TaskEntity? task;

  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late String _description;
  DateTime? _dueDate;
  late TaskPriority _priority;

  @override
  void initState() {
    super.initState();
    _title = widget.task?.title ?? '';
    _description = widget.task?.description ?? '';
    _dueDate = widget.task?.dueDate;
    _priority = widget.task?.priority ?? TaskPriority.medium;
  }

  Future<void> _selectDueDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
              onPrimary: Colors.white,
              surface: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
              onSurface: isDark ? AppTheme.textDark : AppTheme.textLight,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _dueDate) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  void _saveForm() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      if (widget.task == null) {
        // Create new task
        final newTask = TaskEntity(
          id: const Uuid().v4(),
          title: _title,
          description: _description,
          dueDate: _dueDate,
          priority: _priority,
          isCompleted: false,
        );
        context.read<TaskCubit>().addTask(newTask);
      } else {
        // Edit existing task
        final updatedTask = widget.task!.copyWith(
          title: _title,
          description: _description,
          dueDate: _dueDate,
          priority: _priority,
        );
        context.read<TaskCubit>().updateTask(updatedTask);
      }

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'Create Task' : 'Edit Task'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title Field
                Text('Task Title', style: textTheme.titleLarge),
                const SizedBox(height: 8),
                TextFormField(
                  initialValue: _title,
                  decoration: const InputDecoration(
                    hintText: 'Enter task title...',
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a task title';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    _title = value!.trim();
                  },
                ),
                const SizedBox(height: 24),

                // Description Field
                Text('Description', style: textTheme.titleLarge),
                const SizedBox(height: 8),
                TextFormField(
                  initialValue: _description,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: 'Add some details about this task...',
                    contentPadding: EdgeInsets.all(16),
                  ),
                  onSaved: (value) {
                    _description = value?.trim() ?? '';
                  },
                ),
                const SizedBox(height: 24),

                // Priority Selection
                Text('Priority', style: textTheme.titleLarge),
                const SizedBox(height: 12),
                Row(
                  children: TaskPriority.values.map((priority) {
                    final isSelected = _priority == priority;
                    Color priorityColor;
                    String label;
                    Color bg;
                    IconData icon;

                    switch (priority) {
                      case TaskPriority.low:
                        priorityColor = AppTheme.priorityLow;
                        bg = isDark ? AppTheme.priorityLowBgDark : AppTheme.priorityLowBg;
                        label = 'Low';
                        icon = Icons.arrow_downward_rounded;
                        break;
                      case TaskPriority.medium:
                        priorityColor = AppTheme.priorityMedium;
                        bg = isDark ? AppTheme.priorityMediumBgDark : AppTheme.priorityMediumBg;
                        label = 'Medium';
                        icon = Icons.remove_rounded;
                        break;
                      case TaskPriority.high:
                        priorityColor = AppTheme.priorityHigh;
                        bg = isDark ? AppTheme.priorityHighBgDark : AppTheme.priorityHighBg;
                        label = 'High';
                        icon = Icons.arrow_upward_rounded;
                        break;
                    }

                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _priority = priority;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected ? bg : (isDark ? AppTheme.surfaceDark : AppTheme.cardLight),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? priorityColor : Colors.transparent,
                                width: 1.5,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: priorityColor.withOpacity(0.25),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      )
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  icon,
                                  size: 16,
                                  color: isSelected ? priorityColor : (isDark ? AppTheme.textMutedDark : AppTheme.textMutedLight),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  label,
                                  style: TextStyle(
                                    color: isSelected ? priorityColor : (isDark ? AppTheme.textMutedDark : AppTheme.textMutedLight),
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Due Date
                Text('Due Date', style: textTheme.titleLarge),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => _selectDueDate(context),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.surfaceDark : AppTheme.cardLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          color: primaryColor,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _dueDate == null
                                ? 'No due date set'
                                : DateFormat('EEE, MMM d, yyyy').format(_dueDate!),
                            style: TextStyle(
                              color: _dueDate == null
                                  ? (isDark ? AppTheme.textMutedDark : AppTheme.textMutedLight)
                                  : (isDark ? AppTheme.textDark : AppTheme.textLight),
                            ),
                          ),
                        ),
                        if (_dueDate != null)
                          IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () {
                              setState(() {
                                _dueDate = null;
                              });
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                // Save Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _saveForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      widget.task == null ? 'Create Task' : 'Save Changes',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
