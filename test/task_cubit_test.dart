import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/domain/entities/task_entity.dart';
import 'package:todo_app/domain/repositories/task_repository.dart';
import 'package:todo_app/domain/usecases/add_task.dart';
import 'package:todo_app/domain/usecases/delete_task.dart';
import 'package:todo_app/domain/usecases/get_tasks.dart';
import 'package:todo_app/domain/usecases/update_task.dart';
import 'package:todo_app/presentation/cubit/task_cubit.dart';
import 'package:todo_app/presentation/cubit/task_state.dart';

class FakeTaskRepository implements TaskRepository {
  final List<TaskEntity> tasks = [];

  @override
  Future<List<TaskEntity>> getTasks() async {
    return List.from(tasks);
  }

  @override
  Future<void> addTask(TaskEntity task) async {
    tasks.add(task);
  }

  @override
  Future<void> updateTask(TaskEntity task) async {
    final index = tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      tasks[index] = task;
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    tasks.removeWhere((t) => t.id == id);
  }
}

void main() {
  group('TaskCubit Tests', () {
    late FakeTaskRepository fakeRepository;
    late TaskCubit taskCubit;

    setUp(() {
      fakeRepository = FakeTaskRepository();
      taskCubit = TaskCubit(
        getTasksUseCase: GetTasks(fakeRepository),
        addTaskUseCase: AddTask(fakeRepository),
        updateTaskUseCase: UpdateTask(fakeRepository),
        deleteTaskUseCase: DeleteTask(fakeRepository),
      );
    });

    tearDown(() {
      taskCubit.close();
    });

    test('initial state is TaskInitial', () {
      expect(taskCubit.state, isA<TaskInitial>());
    });

    test('loadTasks emits TaskLoading then TaskLoaded', () async {
      final task = TaskEntity(id: '1', title: 'Test Task');
      await fakeRepository.addTask(task);

      final expectedStates = [
        isA<TaskLoading>(),
        isA<TaskLoaded>().having((s) => s.allTasks.length, 'allTasks length', 1),
      ];

      expectLater(taskCubit.stream, emitsInOrder(expectedStates));

      await taskCubit.loadTasks();
    });

    test('addTask adds task and updates list', () async {
      await taskCubit.loadTasks(); // Set state to loaded

      final task = TaskEntity(id: '1', title: 'New Task');
      await taskCubit.addTask(task);

      final state = taskCubit.state;
      expect(state, isA<TaskLoaded>());
      expect((state as TaskLoaded).allTasks.first.title, 'New Task');
    });

    test('toggleTaskCompletion updates state', () async {
      final task = TaskEntity(
        id: '1',
        title: 'Task to Complete',
        isCompleted: false,
      );
      await fakeRepository.addTask(task);
      await taskCubit.loadTasks();

      await taskCubit.toggleTaskCompletion('1');

      final state = taskCubit.state;
      expect(state, isA<TaskLoaded>());
      expect((state as TaskLoaded).allTasks.first.isCompleted, true);
    });

    test('deleteTask removes task', () async {
      final task = TaskEntity(id: '1', title: 'Task to Delete');
      await fakeRepository.addTask(task);
      await taskCubit.loadTasks();

      await taskCubit.deleteTask('1');

      final state = taskCubit.state;
      expect(state, isA<TaskLoaded>());
      expect((state as TaskLoaded).allTasks.isEmpty, true);
    });

    test('filtering completed vs pending tasks works correctly', () async {
      final task1 = TaskEntity(id: '1', title: 'Task 1', isCompleted: true);
      final task2 = TaskEntity(id: '2', title: 'Task 2', isCompleted: false);
      await fakeRepository.addTask(task1);
      await fakeRepository.addTask(task2);
      await taskCubit.loadTasks();

      // Filter Completed
      taskCubit.setFilter(TaskFilter.completed);
      var state = taskCubit.state as TaskLoaded;
      expect(state.filteredTasks.length, 1);
      expect(state.filteredTasks.first.id, '1');

      // Filter Pending
      taskCubit.setFilter(TaskFilter.pending);
      state = taskCubit.state as TaskLoaded;
      expect(state.filteredTasks.length, 1);
      expect(state.filteredTasks.first.id, '2');
    });
  });
}
