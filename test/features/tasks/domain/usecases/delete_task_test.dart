import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:task_manager/features/tasks/domain/repositories/task_repository.dart';
import 'package:task_manager/features/tasks/domain/usecases/delete_task.dart';

import 'delete_task_test.mocks.dart';

@GenerateMocks([TaskRepository])
void main() {
  late MockTaskRepository mockRepository;
  late DeleteTask usecase;

  setUp(() {
    mockRepository = MockTaskRepository();
    usecase = DeleteTask(mockRepository);
  });

  test('deve chamar deleteTask no repositório com o id correto', () async {
    const tId = '1';
    when(mockRepository.deleteTask(tId)).thenAnswer((_) async {});

    await usecase(const DeleteTaskParams(id: tId));

    verify(mockRepository.deleteTask(tId));
    verifyNoMoreInteractions(mockRepository);
  });

  test('deve propagar exceção quando repositório falha', () async {
    const tId = '1';
    when(mockRepository.deleteTask(tId)).thenThrow(Exception('Erro'));

    expect(() => usecase(const DeleteTaskParams(id: tId)), throwsException);
  });
}
