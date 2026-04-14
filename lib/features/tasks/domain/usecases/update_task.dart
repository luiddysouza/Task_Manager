import 'package:task_manager/core/usecases/usecase.dart';
import 'package:task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:task_manager/features/tasks/domain/repositories/task_repository.dart';

class UpdateTask implements UseCase<void, UpdateTaskParams> {
  final TaskRepository repository;

  UpdateTask(this.repository);

  @override
  Future<void> call(UpdateTaskParams params) async {
    await repository.updateTask(params.task);
  }
}

class UpdateTaskParams {
  final TaskEntity task;

  const UpdateTaskParams({required this.task});
}
