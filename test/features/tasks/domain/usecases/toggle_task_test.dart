import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:task_manager/features/tasks/domain/repositories/task_repository.dart';
import 'package:task_manager/features/tasks/domain/usecases/toggle_task.dart';

import 'toggle_task_test.mocks.dart';

@GenerateMocks([TaskRepository])
void main() {
  late MockTaskRepository mockRepository;
  late ToggleTask usecase;

  final tPendingTask = TaskEntity(
    id: '1',
    title: 'Tarefa',
    description: '',
    isCompleted: false,
    createdAt: DateTime(2026, 1, 1),
  );

  final tCompletedTask = TaskEntity(
    id: '2',
    title: 'Tarefa concluída',
    description: '',
    isCompleted: true,
    createdAt: DateTime(2026, 1, 1),
  );

  setUp(() {
    mockRepository = MockTaskRepository();
    usecase = ToggleTask(mockRepository);
  });

  test('deve marcar tarefa pendente como concluída', () async {
    when(mockRepository.getTasks()).thenAnswer((_) async => [tPendingTask]);
    when(mockRepository.updateTask(any)).thenAnswer((_) async {});

    await usecase(const ToggleTaskParams(id: '1'));

    final captured =
        verify(mockRepository.updateTask(captureAny)).captured.first
            as TaskEntity;
    expect(captured.isCompleted, true);
  });

  test('deve marcar tarefa concluída como pendente', () async {
    when(mockRepository.getTasks()).thenAnswer((_) async => [tCompletedTask]);
    when(mockRepository.updateTask(any)).thenAnswer((_) async {});

    await usecase(const ToggleTaskParams(id: '2'));

    final captured =
        verify(mockRepository.updateTask(captureAny)).captured.first
            as TaskEntity;
    expect(captured.isCompleted, false);
  });

  test('deve lançar erro quando tarefa não é encontrada', () async {
    when(mockRepository.getTasks()).thenAnswer((_) async => [tPendingTask]);

    expect(
      () => usecase(const ToggleTaskParams(id: 'inexistente')),
      throwsStateError,
    );
  });
}
