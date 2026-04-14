import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:task_manager/features/tasks/domain/repositories/task_repository.dart';
import 'package:task_manager/features/tasks/domain/usecases/get_tasks.dart';

import 'get_tasks_test.mocks.dart';

@GenerateMocks([TaskRepository])
void main() {
  late MockTaskRepository mockRepository;
  late GetTasks usecase;

  final tTasks = [
    TaskEntity(
      id: '1',
      title: 'Tarefa pendente',
      description: '',
      isCompleted: false,
      createdAt: DateTime(2026, 1, 1),
    ),
    TaskEntity(
      id: '2',
      title: 'Tarefa concluída',
      description: '',
      isCompleted: true,
      createdAt: DateTime(2026, 1, 2),
    ),
  ];

  setUp(() {
    mockRepository = MockTaskRepository();
    usecase = GetTasks(mockRepository);
  });

  test('deve retornar todas as tarefas quando filtro é all', () async {
    when(mockRepository.getTasks()).thenAnswer((_) async => tTasks);

    final result = await usecase(const GetTasksParams());

    expect(result, tTasks);
    verify(mockRepository.getTasks());
    verifyNoMoreInteractions(mockRepository);
  });

  test(
    'deve retornar apenas tarefas pendentes quando filtro é pending',
    () async {
      when(mockRepository.getTasks()).thenAnswer((_) async => tTasks);

      final result = await usecase(
        const GetTasksParams(filter: TaskFilter.pending),
      );

      expect(result.length, 1);
      expect(result.first.isCompleted, false);
    },
  );

  test(
    'deve retornar apenas tarefas concluídas quando filtro é completed',
    () async {
      when(mockRepository.getTasks()).thenAnswer((_) async => tTasks);

      final result = await usecase(
        const GetTasksParams(filter: TaskFilter.completed),
      );

      expect(result.length, 1);
      expect(result.first.isCompleted, true);
    },
  );

  test('deve retornar lista vazia quando não há tarefas', () async {
    when(mockRepository.getTasks()).thenAnswer((_) async => []);

    final result = await usecase(const GetTasksParams());

    expect(result, isEmpty);
  });
}
