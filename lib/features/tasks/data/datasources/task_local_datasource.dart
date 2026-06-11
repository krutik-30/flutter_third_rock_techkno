import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_model.dart';

class TaskLocalDataSource {
  static const String _key = 'tasks_list';

  // Load all tasks from local storage
  Future<List<TaskModel>> getTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> raw = prefs.getStringList(_key) ?? [];
    return raw
        .map((str) => TaskModel.fromJsonString(str))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // Save full list back to local storage
  Future<void> _saveTasks(List<TaskModel> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> raw = tasks.map((t) => t.toJsonString()).toList();
    await prefs.setStringList(_key, raw);
  }

  // Add a single task
  Future<void> addTask(TaskModel task) async {
    final tasks = await getTasks();
    tasks.insert(0, task);
    await _saveTasks(tasks);
  }

  // Add multiple tasks (from AI extraction)
  Future<void> addTasks(List<TaskModel> newTasks) async {
    final tasks = await getTasks();
    tasks.insertAll(0, newTasks);
    await _saveTasks(tasks);
  }

  // Update existing task
  Future<void> updateTask(TaskModel updated) async {
    final tasks = await getTasks();
    final index = tasks.indexWhere((t) => t.id == updated.id);
    if (index != -1) {
      tasks[index] = updated;
      await _saveTasks(tasks);
    }
  }

  // Toggle completion status
  Future<void> toggleStatus(String id, TaskStatus status) async {
    final tasks = await getTasks();
    final index = tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      tasks[index] = tasks[index].copyWith(
        status:    status,
        updatedAt: DateTime.now(),
      );
      await _saveTasks(tasks);
    }
  }

  // Delete task
  Future<void> deleteTask(String id) async {
    final tasks = await getTasks();
    tasks.removeWhere((t) => t.id == id);
    await _saveTasks(tasks);
  }

  // Clear all tasks
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
