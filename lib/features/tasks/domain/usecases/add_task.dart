import 'package:task_manager/core/usecases/usecase.dart';
import 'package:task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:task_manager/features/tasks/domain/repositories/task_repository.dart';

class AddTask implements UseCase<void, AddTaskParams> {
  final TaskRepository repository;

  AddTask(this.repository);

  @override
  Future<void> call(AddTaskParams params) async {
    await repository.addTask(params.task);
  }
}

class AddTaskParams {
  final TaskEntity task;

  const AddTaskParams({required this.task});
}
