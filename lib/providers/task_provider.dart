import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/task.dart';
import '../services/database_service.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Task> get pendingTasks => _tasks.where((t) => !t.isCompleted).toList();
  List<Task> get completedTasks => _tasks.where((t) => t.isCompleted).toList();

  DatabaseService? _db;

  void initialize(String uid, String idToken) {
    _db = DatabaseService(uid: uid, idToken: idToken);
    fetchTasks();
  }

  Future<void> fetchTasks() async {
    if (_db == null) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await _db!.fetchTasks();
    } catch (e) {
      _errorMessage = 'Failed to load tasks. Check your connection.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTask(String uid, String idToken, Task task) async {
    _tasks.insert(0, task);
    notifyListeners();

    try {
      final url = Uri.parse(
          'https://todoapp-21b40-default-rtdb.firebaseio.com/users/$uid/tasks/${task.id}.json?auth=$idToken');
      await http.put(url, body: jsonEncode(task.toJson()));
    } catch (e) {
      _tasks.removeWhere((t) => t.id == task.id);
      _errorMessage = 'Failed to add task.';
      notifyListeners();
    }
  }

  Future<void> updateTask(String uid, String idToken, Task updatedTask) async {
    final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
    if (index == -1) return;

    final oldTask = _tasks[index];
    _tasks[index] = updatedTask;
    notifyListeners();

    try {
      final url = Uri.parse(
          'https://todoapp-21b40-default-rtdb.firebaseio.com/users/$uid/tasks/${updatedTask.id}.json?auth=$idToken');
      await http.patch(url, body: jsonEncode(updatedTask.toJson()));
    } catch (e) {
      _tasks[index] = oldTask;
      _errorMessage = 'Failed to update task.';
      notifyListeners();
    }
  }

  Future<void> deleteTask(String uid, String idToken, String taskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;

    final removedTask = _tasks[index];
    _tasks.removeAt(index);
    notifyListeners();

    try {
      final url = Uri.parse(
          'https://todoapp-21b40-default-rtdb.firebaseio.com/users/$uid/tasks/$taskId.json?auth=$idToken');
      await http.delete(url);
    } catch (e) {
      _tasks.insert(index, removedTask);
      _errorMessage = 'Failed to delete task.';
      notifyListeners();
    }
  }

  Future<void> toggleTaskCompletion(
      String uid, String idToken, String taskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;

    final updatedTask = _tasks[index].copyWith(
      isCompleted: !_tasks[index].isCompleted,
    );
    await updateTask(uid, idToken, updatedTask);
  }

  void clearTasks() {
    _tasks = [];
    _db = null;
    notifyListeners();
  }
}