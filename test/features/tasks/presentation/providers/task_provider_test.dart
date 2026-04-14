import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:task_manager/features/tasks/domain/usecases/add_task.dart';
import 'package:task_manager/features/tasks/domain/usecases/delete_task.dart';
import 'package:task_manager/features/tasks/domain/usecases/get_tasks.dart';
import 'package:task_manager/features/tasks/domain/usecases/toggle_task.dart';
import 'package:task_manager/features/tasks/domain/usecases/update_task.dart';
import 'package:task_manager/features/tasks/presentation/providers/task_provider.dart';

import 'task_provider_test.mocks.dart';

@GenerateMocks([GetTasks, AddTask, UpdateTask, DeleteTask, ToggleTask])
void main() {
  late MockGetTasks mockGetTasks;
  late MockAddTask mockAddTask;
  late MockUpdateTask mockUpdateTask;
  late MockDeleteTask mockDeleteTask;
  late MockToggleTask mockToggleTask;
  late TaskProvider provider;

  final tTask = TaskEntity(
    id: '1',
    title: 'Tarefa',
    description: '',
    isCompleted: false,
    createdAt: DateTime(2026, 1, 1),
  );

  setUp(() {
    mockGetTasks = MockGetTasks();
    mockAddTask = MockAddTask();
    mockUpdateTask = MockUpdateTask();
    mockDeleteTask = MockDeleteTask();
    mockToggleTask = MockToggleTask();

    provider = TaskProvider(
      getTasks: mockGetTasks,
      addTask: mockAddTask,
      updateTask: mockUpdateTask,
      deleteTask: mockDeleteTask,
      toggleTask: mockToggleTask,
    );

    when(mockGetTasks(any)).thenAnswer((_) async => [tTask]);
  });

  group('loadTasks', () {
    test('deve atualizar lista de tarefas após carregar', () async {
      await provider.loadTasks();

      expect(provider.tasks, [tTask]);
      expect(provider.isLoading, false);
      expect(provider.errorMessage, null);
    });

    test('deve definir errorMessage quando getTasks falha', () async {
      when(mockGetTasks(any)).thenThrow(Exception('Erro'));

      await provider.loadTasks();

      expect(provider.errorMessage, isNotNull);
      expect(provider.tasks, isEmpty);
    });
  });

  group('addTask', () {
    test('deve chamar usecase e recarregar tarefas', () async {
      when(mockAddTask(any)).thenAnswer((_) async {});
      when(mockGetTasks(any)).thenAnswer((_) async => [tTask]);

      await provider.addTask(tTask);

      verify(mockAddTask(any));
      verify(mockGetTasks(any));
    });
  });

  group('deleteTask', () {
    test('deve chamar usecase e recarregar tarefas', () async {
      when(mockDeleteTask(any)).thenAnswer((_) async {});

      await provider.deleteTask('1');

      verify(mockDeleteTask(any));
    });
  });

  group('toggleTask', () {
    test('deve chamar usecase e recarregar tarefas', () async {
      when(mockToggleTask(any)).thenAnswer((_) async {});

      await provider.toggleTask('1');

      verify(mockToggleTask(any));
    });
  });

  group('setFilter', () {
    test('deve atualizar filtro ativo e recarregar tarefas', () async {
      provider.setFilter(TaskFilter.completed);

      await Future.delayed(Duration.zero);

      expect(provider.activeFilter, TaskFilter.completed);
      verify(mockGetTasks(any));
    });

    test('não deve recarregar se filtro for o mesmo', () async {
      await provider.loadTasks();
      clearInteractions(mockGetTasks);

      provider.setFilter(TaskFilter.all);

      verifyNever(mockGetTasks(any));
    });
  });
}
