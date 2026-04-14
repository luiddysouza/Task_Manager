import 'package:flutter/material.dart';
import 'package:task_manager/features/tasks/domain/entities/task_entity.dart';
import 'package:task_manager/features/tasks/domain/usecases/add_task.dart';
import 'package:task_manager/features/tasks/domain/usecases/delete_task.dart';
import 'package:task_manager/features/tasks/domain/usecases/get_tasks.dart';
import 'package:task_manager/features/tasks/domain/usecases/toggle_task.dart';
import 'package:task_manager/features/tasks/domain/usecases/update_task.dart';

class TaskProvider extends ChangeNotifier {
  final GetTasks _getTasks;
  final AddTask _addTask;
  final UpdateTask _updateTask;
  final DeleteTask _deleteTask;
  final ToggleTask _toggleTask;

  TaskProvider({
    required GetTasks getTasks,
    required AddTask addTask,
    required UpdateTask updateTask,
    required DeleteTask deleteTask,
    required ToggleTask toggleTask,
  }) : _getTasks = getTasks,
       _addTask = addTask,
       _updateTask = updateTask,
       _deleteTask = deleteTask,
       _toggleTask = toggleTask;

  List<TaskEntity> _tasks = [];
  TaskFilter _activeFilter = TaskFilter.all;
  bool _isLoading = false;
  String? _errorMessage;

  List<TaskEntity> get tasks => _tasks;
  TaskFilter get activeFilter => _activeFilter;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadTasks() async {
    _setLoading(true);
    try {
      _tasks = await _getTasks(GetTasksParams(filter: _activeFilter));
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Erro ao carregar tarefas.';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addTask(TaskEntity task) async {
    try {
      await _addTask(AddTaskParams(task: task));
      await loadTasks();
    } catch (e) {
      _errorMessage = 'Erro ao adicionar tarefa.';
      notifyListeners();
    }
  }

  Future<void> updateTask(TaskEntity task) async {
    try {
      await _updateTask(UpdateTaskParams(task: task));
      await loadTasks();
    } catch (e) {
      _errorMessage = 'Erro ao atualizar tarefa.';
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _deleteTask(DeleteTaskParams(id: id));
      await loadTasks();
    } catch (e) {
      _errorMessage = 'Erro ao deletar tarefa.';
      notifyListeners();
    }
  }

  Future<void> toggleTask(String id) async {
    try {
      await _toggleTask(ToggleTaskParams(id: id));
      await loadTasks();
    } catch (e) {
      _errorMessage = 'Erro ao atualizar tarefa.';
      notifyListeners();
    }
  }

  void setFilter(TaskFilter filter) {
    if (_activeFilter == filter) return;
    _activeFilter = filter;
    loadTasks();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
