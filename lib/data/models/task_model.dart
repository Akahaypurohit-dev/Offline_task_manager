import 'package:hive/hive.dart';
import '../../domain/entities/task_entity.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final DateTime? dueDate;

  @HiveField(4)
  final int priorityIndex;

  @HiveField(5)
  final bool isCompleted;

  TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    this.dueDate,
    this.priorityIndex = 1, // 1 corresponds to TaskPriority.medium
    this.isCompleted = false,
  });

  factory TaskModel.fromEntity(TaskEntity entity) {
    return TaskModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      dueDate: entity.dueDate,
      priorityIndex: entity.priority.index,
      isCompleted: entity.isCompleted,
    );
  }

  TaskEntity toEntity() {
    // Safe lookup for enum values
    final priority = (priorityIndex >= 0 && priorityIndex < TaskPriority.values.length)
        ? TaskPriority.values[priorityIndex]
        : TaskPriority.medium;

    return TaskEntity(
      id: id,
      title: title,
      description: description,
      dueDate: dueDate,
      priority: priority,
      isCompleted: isCompleted,
    );
  }
}
