import '../../domain/entities/task_entity.dart';

enum TaskFilter {
  all,
  completed,
  pending,
}

enum TaskSort {
  none,
  dueDate,
  priority,
}

abstract class TaskState {
  const TaskState();
}

class TaskInitial extends TaskState {
  const TaskInitial();
}

class TaskLoading extends TaskState {
  const TaskLoading();
}

class TaskLoaded extends TaskState {
  final List<TaskEntity> allTasks;
  final List<TaskEntity> filteredTasks;
  final TaskFilter filter;
  final TaskSort sort;
  final String searchQuery;

  const TaskLoaded({
    required this.allTasks,
    required this.filteredTasks,
    this.filter = TaskFilter.all,
    this.sort = TaskSort.none,
    this.searchQuery = '',
  });

  TaskLoaded copyWith({
    List<TaskEntity>? allTasks,
    List<TaskEntity>? filteredTasks,
    TaskFilter? filter,
    TaskSort? sort,
    String? searchQuery,
  }) {
    return TaskLoaded(
      allTasks: allTasks ?? this.allTasks,
      filteredTasks: filteredTasks ?? this.filteredTasks,
      filter: filter ?? this.filter,
      sort: sort ?? this.sort,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskLoaded &&
          runtimeType == other.runtimeType &&
          allTasks == other.allTasks &&
          filteredTasks == other.filteredTasks &&
          filter == other.filter &&
          sort == other.sort &&
          searchQuery == other.searchQuery;

  @override
  int get hashCode =>
      allTasks.hashCode ^
      filteredTasks.hashCode ^
      filter.hashCode ^
      sort.hashCode ^
      searchQuery.hashCode;
}

class TaskError extends TaskState {
  final String message;

  const TaskError(this.message);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskError &&
          runtimeType == other.runtimeType &&
          message == other.message;

  @override
  int get hashCode => message.hashCode;
}
