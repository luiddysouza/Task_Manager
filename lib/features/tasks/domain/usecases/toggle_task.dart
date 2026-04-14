import 'package:task_manager/core/usecases/usecase.dart';
import 'package:task_manager/features/tasks/domain/repositories/task_repository.dart';

class ToggleTask implements UseCase<void, ToggleTaskParams> {
  final TaskRepository repository;

  ToggleTask(this.repository);

  @override
  Future<void> call(ToggleTaskParams params) async {
    final tasks = await repository.getTasks();
    final task = tasks.firstWhere((t) => t.id == params.id);
    final updated = task.copyWith(isCompleted: !task.isCompleted);
    await repository.updateTask(updated);
  }
}

class ToggleTaskParams {
  final String id;

  const ToggleTaskParams({required this.id});
}
