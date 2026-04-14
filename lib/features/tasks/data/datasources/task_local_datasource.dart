import 'package:hive_flutter/hive_flutter.dart';
import 'package:task_manager/core/errors/failures.dart';
import 'package:task_manager/features/tasks/data/models/task_model.dart';

abstract class TaskLocalDataSource {
  Future<List<TaskModel>> getTasks();
  Future<void> saveTask(TaskModel task);
  Future<void> deleteTask(String id);
}

class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  static const String _boxName = 'tasks';

  Box<TaskModel> get _box => Hive.box<TaskModel>(_boxName);

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(TaskModelAdapter());
    await Hive.openBox<TaskModel>(_boxName);
  }

  @override
  Future<List<TaskModel>> getTasks() async {
    try {
      return _box.values.toList();
    } catch (e) {
      throw const CacheFailure('Erro ao buscar tarefas.');
    }
  }

  @override
  Future<void> saveTask(TaskModel task) async {
    try {
      await _box.put(task.id, task);
    } catch (e) {
      throw const CacheFailure('Erro ao salvar tarefa.');
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    try {
      await _box.delete(id);
    } catch (e) {
      throw const CacheFailure('Erro ao deletar tarefa.');
    }
  }
}
