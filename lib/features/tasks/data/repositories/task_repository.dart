import '../../../../core/utils/failures.dart';
import '../datasources/task_local_datasource.dart';
import '../models/task_model.dart';

class TaskRepository {
  final TaskLocalDataSource localDataSource;
  const TaskRepository({required this.localDataSource});

  Future<List<TaskModel>> getTasks() async {
    try {
      return await localDataSource.getTasks();
    } catch (e) {
      throw const UnknownFailure();
    }
  }

  Future<void> addTask(TaskModel task) async {
    try {
      await localDataSource.addTask(task);
    } catch (e) {
      throw const UnknownFailure();
    }
  }

  Future<void> addTasks(List<TaskModel> tasks) async {
    try {
      await localDataSource.addTasks(tasks);
    } catch (e) {
      throw const UnknownFailure();
    }
  }

  Future<void> updateTask(TaskModel task) async {
    try {
      await localDataSource.updateTask(task);
    } catch (e) {
      throw const UnknownFailure();
    }
  }

  Future<void> toggleStatus(String id, TaskStatus status) async {
    try {
      await localDataSource.toggleStatus(id, status);
    } catch (e) {
      throw const UnknownFailure();
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await localDataSource.deleteTask(id);
    } catch (e) {
      throw const UnknownFailure();
    }
  }
}
