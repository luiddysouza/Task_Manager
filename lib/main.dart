import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_manager/features/tasks/data/datasources/task_local_datasource.dart';
import 'package:task_manager/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:task_manager/features/tasks/domain/usecases/add_task.dart';
import 'package:task_manager/features/tasks/domain/usecases/delete_task.dart';
import 'package:task_manager/features/tasks/domain/usecases/get_tasks.dart';
import 'package:task_manager/features/tasks/domain/usecases/toggle_task.dart';
import 'package:task_manager/features/tasks/domain/usecases/update_task.dart';
import 'package:task_manager/features/tasks/presentation/pages/tasks_page.dart';
import 'package:task_manager/features/tasks/presentation/providers/task_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await TaskLocalDataSourceImpl.init();
  runApp(const TaskManagerApp());
}

class TaskManagerApp extends StatelessWidget {
  const TaskManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dataSource = TaskLocalDataSourceImpl();
    final repository = TaskRepositoryImpl(dataSource: dataSource);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => TaskProvider(
            getTasks: GetTasks(repository),
            addTask: AddTask(repository),
            updateTask: UpdateTask(repository),
            deleteTask: DeleteTask(repository),
            toggleTask: ToggleTask(repository),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Task Manager',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: const TasksPage(),
      ),
    );
  }
}
