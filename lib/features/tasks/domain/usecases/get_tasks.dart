import 'package:task_manager/core/usecases/usecase.dart';
import 'package:task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:task_manager/features/tasks/domain/repositories/task_repository.dart';

class GetTasks implements UseCase<List<TaskEntity>, GetTasksParams> {
  final TaskRepository repository;

  GetTasks(this.repository);

  @override
  Future<List<TaskEntity>> call(GetTasksParams params) async {
    final tasks = await repository.getTasks();

    switch (params.filter) {
      case TaskFilter.pending:
        return tasks.where((t) => !t.isCompleted).toList();
      case TaskFilter.completed:
        return tasks.where((t) => t.isCompleted).toList();
      case TaskFilter.all:
        return tasks;
    }
  }
}

enum TaskFilter { all, pending, completed }

class GetTasksParams {
  final TaskFilter filter;

  const GetTasksParams({this.filter = TaskFilter.all});
}
