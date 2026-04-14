import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:task_manager/features/tasks/domain/repositories/task_repository.dart';
import 'package:task_manager/features/tasks/domain/usecases/add_task.dart';

import 'add_task_test.mocks.dart';

@GenerateMocks([TaskRepository])
void main() {
  late MockTaskRepository mockRepository;
  late AddTask usecase;

  final tTask = TaskEntity(
    id: '1',
    title: 'Nova tarefa',
    description: 'Descrição',
    isCompleted: false,
    createdAt: DateTime(2026, 1, 1),
  );

  setUp(() {
    mockRepository = MockTaskRepository();
    usecase = AddTask(mockRepository);
  });

  test('deve chamar addTask no repositório com a tarefa correta', () async {
    when(mockRepository.addTask(tTask)).thenAnswer((_) async {});

    await usecase(AddTaskParams(task: tTask));

    verify(mockRepository.addTask(tTask));
    verifyNoMoreInteractions(mockRepository);
  });

  test('deve propagar exceção quando repositório falha', () async {
    when(mockRepository.addTask(tTask)).thenThrow(Exception('Erro'));

    expect(() => usecase(AddTaskParams(task: tTask)), throwsException);
  });
}
