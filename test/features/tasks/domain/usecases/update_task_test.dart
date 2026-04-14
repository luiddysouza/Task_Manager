import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:task_manager/features/tasks/domain/repositories/task_repository.dart';
import 'package:task_manager/features/tasks/domain/usecases/update_task.dart';

import 'update_task_test.mocks.dart';

@GenerateMocks([TaskRepository])
void main() {
  late MockTaskRepository mockRepository;
  late UpdateTask usecase;

  final tTask = TaskEntity(
    id: '1',
    title: 'Tarefa atualizada',
    description: 'Nova descrição',
    isCompleted: false,
    createdAt: DateTime(2026, 1, 1),
  );

  setUp(() {
    mockRepository = MockTaskRepository();
    usecase = UpdateTask(mockRepository);
  });

  test('deve chamar updateTask no repositório com a tarefa correta', () async {
    when(mockRepository.updateTask(tTask)).thenAnswer((_) async {});

    await usecase(UpdateTaskParams(task: tTask));

    verify(mockRepository.updateTask(tTask));
    verifyNoMoreInteractions(mockRepository);
  });

  test('deve propagar exceção quando repositório falha', () async {
    when(mockRepository.updateTask(tTask)).thenThrow(Exception('Erro'));

    expect(() => usecase(UpdateTaskParams(task: tTask)), throwsException);
  });
}
