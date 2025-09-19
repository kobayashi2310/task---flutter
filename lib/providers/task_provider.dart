import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:task_management_app/models/task.dart';
import 'package:task_management_app/api/api_service.dart';

class TaskProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchTasks() async {
    _setLoading(true);
    _clearError();

    try {
      _tasks = await _apiService.getTasks();
    } on SocketException {
      _setError('サーバーに接続できませんでした。ネットワークを確認してください。');
    } catch (e) {
      _setError('タスクの読み込みに失敗しました:$e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addTask(String title, String? description) async {
    _setLoading(true);
    _clearError();

    try {
      final newTask = await _apiService.createTask(title, description);
      if (newTask != null) {
        _tasks.add(newTask);
      }
    } catch (e) {
      _setError('タスクの追加に失敗しました:$e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> toggleTaskCompletion(Task task) async {
    _clearError();

    final originalSatus = task.completed;
    task.completed = !task.completed;
    notifyListeners();

    try {
      final updatedTask = await _apiService.updateTask(task);
      if (updatedTask == null) {
        task.completed = originalSatus;
      }
    } catch (e) {
      _setError('タスクの更新に失敗しました:$e');
      task.completed = originalSatus;
    } finally {
      notifyListeners();
    }
  }

  Future<void> deleteTask(int taskId) async {
    _clearError();
    final originalTasks = List<Task>.from(_tasks);
    _tasks.removeWhere((task) => task.id == taskId);
    notifyListeners();

    try {
      final success = await _apiService.deleteTask(taskId);
      if (!success) {
        _tasks = originalTasks;
      }
    } catch (e) {
      _setError('タスクの削除に失敗しました:$e');
      _tasks = originalTasks;
    } finally {
      notifyListeners();
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }
}
