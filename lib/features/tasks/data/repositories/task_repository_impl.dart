import 'package:task_manager/core/errors/failures.dart';
import 'package:task_manager/features/tasks/data/datasources/task_local_datasource.dart';
import 'package:task_manager/features/tasks/data/models/task_model.dart';
import 'package:task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:task_manager/features/tasks/domain/repositories/task_repository.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskLocalDataSource dataSource;

  TaskRepositoryImpl({required this.dataSource});

  @override
  Future<List<TaskEntity>> getTasks() async {
    try {
      final models = await dataSource.getTasks();
      return models.map((m) => m.toEntity()).toList();
    } on CacheFailure {
      rethrow;
    } catch (e) {
      throw const CacheFailure();
    }
  }

  @override
  Future<void> addTask(TaskEntity task) async {
    try {
      await dataSource.saveTask(TaskModel.fromEntity(task));
    } on CacheFailure {
      rethrow;
    } catch (e) {
      throw const CacheFailure();
    }
  }

  @override
  Future<void> updateTask(TaskEntity task) async {
    try {
      await dataSource.saveTask(TaskModel.fromEntity(task));
    } on CacheFailure {
      rethrow;
    } catch (e) {
      throw const CacheFailure();
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    try {
      await dataSource.deleteTask(id);
    } on CacheFailure {
      rethrow;
    } catch (e) {
      throw const CacheFailure();
    }
  }
}
