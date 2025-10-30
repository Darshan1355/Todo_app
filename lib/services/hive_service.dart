import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';

class HiveService {
  static const String _boxName = 'tasksBox';
  static final HiveService _instance = HiveService._internal();
  factory HiveService() => _instance;
  HiveService._internal();

  // Initialize Hive
  Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TaskModelAdapter());
    }
    await Hive.openBox<TaskModel>(_boxName);
  }

  Box<TaskModel> get box => Hive.box<TaskModel>(_boxName);

  // Add new task
  Future<void> addTask(TaskModel task) async => await box.add(task);

  // Delete task by index
  Future<void> deleteTask(int index) async => await box.deleteAt(index);

  // Update task at index
  Future<void> updateTask(int index, TaskModel task) async =>
      await box.putAt(index, task);

  // Get all tasks
  List<TaskModel> getTasks() => box.values.toList();
}
