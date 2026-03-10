import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task.dart';

class DatabaseService {
  static const String _baseUrl =
      'https://todoapp-21b40-default-rtdb.firebaseio.com';

  final String uid;
  final String idToken;

  DatabaseService({required this.uid, required this.idToken});

  String get _tasksUrl => '$_baseUrl/users/$uid/tasks';

  Future<List<Task>> fetchTasks() async {
    final url = Uri.parse('$_tasksUrl.json?auth=$idToken');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data == null) return [];

      final List<Task> tasks = [];
      (data as Map<String, dynamic>).forEach((taskId, taskData) {
        tasks.add(Task.fromJson(taskId, taskData));
      });

      tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return tasks;
    } else {
      throw Exception('Failed to fetch tasks: ${response.body}');
    }
  }

  Future<void> addTask(Task task) async {
    final url = Uri.parse('$_tasksUrl/${task.id}.json?auth=$idToken');
    final response = await http.put(url, body: json.encode(task.toJson()));

    if (response.statusCode != 200) {
      throw Exception('Failed to add task: ${response.body}');
    }
  }

  Future<void> updateTask(Task task) async {
    final url = Uri.parse('$_tasksUrl/${task.id}.json?auth=$idToken');
    final response = await http.patch(url, body: json.encode(task.toJson()));

    if (response.statusCode != 200) {
      throw Exception('Failed to update task: ${response.body}');
    }
  }

  Future<void> deleteTask(String taskId) async {
    final url = Uri.parse('$_tasksUrl/$taskId.json?auth=$idToken');
    final response = await http.delete(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to delete task: ${response.body}');
    }
  }
}