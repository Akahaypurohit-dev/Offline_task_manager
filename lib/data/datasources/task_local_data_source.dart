import 'package:hive/hive.dart';
import '../models/task_model.dart';

abstract class TaskLocalDataSource {
  Future<List<TaskModel>> getTasks();
  Future<void> addTask(TaskModel task);
  Future<void> updateTask(TaskModel task);
  Future<void> deleteTask(String id);
}

class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  final Box<TaskModel> taskBox;

  TaskLocalDataSourceImpl({required this.taskBox});

  @override
  Future<List<TaskModel>> getTasks() async {
    try {
      return taskBox.values.toList();
    } catch (e) {
      throw Exception("Failed to load tasks from local storage: $e");
    }
  }

  @override
  Future<void> addTask(TaskModel task) async {
    try {
      await taskBox.put(task.id, task);
    } catch (e) {
      throw Exception("Failed to add task: $e");
    }
  }

  @override
  Future<void> updateTask(TaskModel task) async {
    try {
      await taskBox.put(task.id, task);
    } catch (e) {
      throw Exception("Failed to update task: $e");
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    try {
      await taskBox.delete(id);
    } catch (e) {
      throw Exception("Failed to delete task: $e");
    }
  }
}
