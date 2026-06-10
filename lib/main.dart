import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'data/datasources/task_local_data_source.dart';
import 'data/models/task_model.dart';
import 'data/repositories/task_repository_impl.dart';
import 'domain/repositories/task_repository.dart';
import 'domain/usecases/add_task.dart';
import 'domain/usecases/delete_task.dart';
import 'domain/usecases/get_tasks.dart';
import 'domain/usecases/update_task.dart';
import 'presentation/cubit/task_cubit.dart';
import 'presentation/cubit/theme_cubit.dart';
import 'presentation/screens/task_list_screen.dart';
import 'presentation/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Adapter
  Hive.registerAdapter(TaskModelAdapter());

  // Open Boxes
  final taskBox = await Hive.openBox<TaskModel>('tasks');
  final settingsBox = await Hive.openBox('settings');

  // Dependencies
  final localDataSource = TaskLocalDataSourceImpl(taskBox: taskBox);
  final taskRepository = TaskRepositoryImpl(localDataSource: localDataSource);

  runApp(MyApp(
    taskRepository: taskRepository,
    settingsBox: settingsBox,
  ));
}

class MyApp extends StatelessWidget {
  final TaskRepository taskRepository;
  final Box settingsBox;

  const MyApp({
    super.key,
    required this.taskRepository,
    required this.settingsBox,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(
          create: (context) => ThemeCubit(settingsBox),
        ),
        BlocProvider<TaskCubit>(
          create: (context) => TaskCubit(
            getTasksUseCase: GetTasks(taskRepository),
            addTaskUseCase: AddTask(taskRepository),
            updateTaskUseCase: UpdateTask(taskRepository),
            deleteTaskUseCase: DeleteTask(taskRepository),
          )..loadTasks(),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'Task Manager',
            debugShowCheckedModeBanner: false,
            themeMode: themeMode,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: const TaskListScreen(),
          );
        },
      ),
    );
  }
}
