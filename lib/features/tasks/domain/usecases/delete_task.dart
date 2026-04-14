import 'package:task_manager/core/usecases/usecase.dart';
import 'package:task_manager/features/tasks/domain/repositories/task_repository.dart';

class DeleteTask implements UseCase<void, DeleteTaskParams> {
  final TaskRepository repository;

  DeleteTask(this.repository);

  @override
  Future<void> call(DeleteTaskParams params) async {
    await repository.deleteTask(params.id);
  }
}

class DeleteTaskParams {
  final String id;

  const DeleteTaskParams({required this.id});
}
