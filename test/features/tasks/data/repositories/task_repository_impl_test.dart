import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:task_manager/core/errors/failures.dart';
import 'package:task_manager/features/tasks/data/datasources/task_local_datasource.dart';
import 'package:task_manager/features/tasks/data/models/task_model.dart';
import 'package:task_manager/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:task_manager/features/tasks/domain/entities/task_entity.dart';

import 'task_repository_impl_test.mocks.dart';

@GenerateMocks([TaskLocalDataSource])
void main() {
  late MockTaskLocalDataSource mockDataSource;
  late TaskRepositoryImpl repository;

  final tModel = TaskModel(
    id: '1',
    title: 'Tarefa',
    description: 'Descrição',
    isCompleted: false,
    createdAt: DateTime(2026, 1, 1),
  );

  final tEntity = TaskEntity(
    id: '1',
    title: 'Tarefa',
    description: 'Descrição',
    isCompleted: false,
    createdAt: DateTime(2026, 1, 1),
  );

  setUp(() {
    mockDataSource = MockTaskLocalDataSource();
    repository = TaskRepositoryImpl(dataSource: mockDataSource);
  });

  group('getTasks', () {
    test(
      'deve retornar lista de entidades quando datasource tem sucesso',
      () async {
        when(mockDataSource.getTasks()).thenAnswer((_) async => [tModel]);

        final result = await repository.getTasks();

        expect(result, [tEntity]);
      },
    );

    test('deve lançar CacheFailure quando datasource falha', () async {
      when(mockDataSource.getTasks()).thenThrow(const CacheFailure());

      expect(() => repository.getTasks(), throwsA(isA<CacheFailure>()));
    });
  });

  group('addTask', () {
    test('deve chamar saveTask no datasource', () async {
      when(mockDataSource.saveTask(any)).thenAnswer((_) async {});

      await repository.addTask(tEntity);

      verify(mockDataSource.saveTask(any));
    });

    test('deve lançar CacheFailure quando datasource falha', () async {
      when(mockDataSource.saveTask(any)).thenThrow(const CacheFailure());

      expect(() => repository.addTask(tEntity), throwsA(isA<CacheFailure>()));
    });
  });

  group('deleteTask', () {
    test('deve chamar deleteTask no datasource com o id correto', () async {
      when(mockDataSource.deleteTask('1')).thenAnswer((_) async {});

      await repository.deleteTask('1');

      verify(mockDataSource.deleteTask('1'));
    });

    test('deve lançar CacheFailure quando datasource falha', () async {
      when(mockDataSource.deleteTask('1')).thenThrow(const CacheFailure());

      expect(() => repository.deleteTask('1'), throwsA(isA<CacheFailure>()));
    });
  });
}
