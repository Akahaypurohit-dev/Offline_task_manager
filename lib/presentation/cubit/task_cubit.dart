import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/usecases/add_task.dart';
import '../../domain/usecases/delete_task.dart';
import '../../domain/usecases/get_tasks.dart';
import '../../domain/usecases/update_task.dart';
import 'task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  final GetTasks getTasksUseCase;
  final AddTask addTaskUseCase;
  final UpdateTask updateTaskUseCase;
  final DeleteTask deleteTaskUseCase;

  TaskCubit({
    required this.getTasksUseCase,
    required this.addTaskUseCase,
    required this.updateTaskUseCase,
    required this.deleteTaskUseCase,
  }) : super(const TaskInitial());

  Future<void> loadTasks() async {
    emit(const TaskLoading());
    try {
      final tasks = await getTasksUseCase();
      final currentState = state;

      TaskFilter filter = TaskFilter.all;
      TaskSort sort = TaskSort.none;
      String query = '';
      if (currentState is TaskLoaded) {
        filter = currentState.filter;
        sort = currentState.sort;
        query = currentState.searchQuery;
      }

      final processed = _processTasks(tasks, filter, sort, query);
      emit(TaskLoaded(
        allTasks: tasks,
        filteredTasks: processed,
        filter: filter,
        sort: sort,
        searchQuery: query,
      ));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> addTask(TaskEntity task) async {
    final currentState = state;
    if (currentState is TaskLoaded) {
      try {
        await addTaskUseCase(task);
        final updatedAll = List<TaskEntity>.from(currentState.allTasks)..add(task);
        final processed = _processTasks(updatedAll, currentState.filter, currentState.sort, currentState.searchQuery);
        emit(currentState.copyWith(
          allTasks: updatedAll,
          filteredTasks: processed,
        ));
      } catch (e) {
        emit(TaskError(e.toString()));
      }
    }
  }

  Future<void> updateTask(TaskEntity task) async {
    final currentState = state;
    if (currentState is TaskLoaded) {
      try {
        await updateTaskUseCase(task);
        final updatedAll = currentState.allTasks.map((t) => t.id == task.id ? task : t).toList();
        final processed = _processTasks(updatedAll, currentState.filter, currentState.sort, currentState.searchQuery);
        emit(currentState.copyWith(
          allTasks: updatedAll,
          filteredTasks: processed,
        ));
      } catch (e) {
        emit(TaskError(e.toString()));
      }
    }
  }

  Future<void> deleteTask(String id) async {
    final currentState = state;
    if (currentState is TaskLoaded) {
      try {
        await deleteTaskUseCase(id);
        final updatedAll = currentState.allTasks.where((t) => t.id != id).toList();
        final processed = _processTasks(updatedAll, currentState.filter, currentState.sort, currentState.searchQuery);
        emit(currentState.copyWith(
          allTasks: updatedAll,
          filteredTasks: processed,
        ));
      } catch (e) {
        emit(TaskError(e.toString()));
      }
    }
  }

  Future<void> toggleTaskCompletion(String id) async {
    final currentState = state;
    if (currentState is TaskLoaded) {
      try {
        final task = currentState.allTasks.firstWhere((t) => t.id == id);
        final updatedTask = task.copyWith(isCompleted: !task.isCompleted);
        await updateTask(updatedTask);
      } catch (e) {
        emit(TaskError(e.toString()));
      }
    }
  }

  void setFilter(TaskFilter filter) {
    final currentState = state;
    if (currentState is TaskLoaded) {
      final processed = _processTasks(currentState.allTasks, filter, currentState.sort, currentState.searchQuery);
      emit(currentState.copyWith(
        filter: filter,
        filteredTasks: processed,
      ));
    }
  }

  void setSort(TaskSort sort) {
    final currentState = state;
    if (currentState is TaskLoaded) {
      final processed = _processTasks(currentState.allTasks, currentState.filter, sort, currentState.searchQuery);
      emit(currentState.copyWith(
        sort: sort,
        filteredTasks: processed,
      ));
    }
  }

  void setSearchQuery(String query) {
    final currentState = state;
    if (currentState is TaskLoaded) {
      final processed = _processTasks(currentState.allTasks, currentState.filter, currentState.sort, query);
      emit(currentState.copyWith(
        searchQuery: query,
        filteredTasks: processed,
      ));
    }
  }

  List<TaskEntity> _processTasks(List<TaskEntity> tasks, TaskFilter filter, TaskSort sort, String query) {
    var list = List<TaskEntity>.from(tasks);

    // 1. Filtering
    if (filter == TaskFilter.completed) {
      list = list.where((t) => t.isCompleted).toList();
    } else if (filter == TaskFilter.pending) {
      list = list.where((t) => !t.isCompleted).toList();
    }

    // 2. Searching
    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      list = list.where((t) => t.title.toLowerCase().contains(q) || t.description.toLowerCase().contains(q)).toList();
    }

    // 3. Sorting
    if (sort == TaskSort.dueDate) {
      list.sort((a, b) {
        if (a.dueDate == null && b.dueDate == null) return 0;
        if (a.dueDate == null) return 1;
        if (b.dueDate == null) return -1;
        return a.dueDate!.compareTo(b.dueDate!);
      });
    } else if (sort == TaskSort.priority) {
      list.sort((a, b) => b.priority.index.compareTo(a.priority.index)); // High (2) -> Medium (1) -> Low (0)
    }

    return list;
  }
}
