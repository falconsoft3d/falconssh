import 'dart:async';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/scheduled_task.dart';
import '../models/server.dart';
import '../services/ssh_service.dart';

class ScheduledTaskProvider with ChangeNotifier {
  List<ScheduledTask> _tasks = [];
  Timer? _schedulerTimer;
  bool _isLoading = false;

  List<ScheduledTask> get tasks => _tasks;
  bool get isLoading => _isLoading;
  List<ScheduledTask> get pendingTasks => _tasks.where((t) => t.status == 'pending').toList();

  ScheduledTaskProvider() {
    _loadTasks();
    _startScheduler();
  }

  @override
  void dispose() {
    _schedulerTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    _isLoading = true;
    notifyListeners();
    _tasks = await DatabaseHelper.instance.getAllScheduledTasks();
    _isLoading = false;
    notifyListeners();
  }

  void _startScheduler() {
    // Check every 30 seconds
    _schedulerTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _checkAndExecuteTasks();
    });
  }

  Future<void> _checkAndExecuteTasks() async {
    final now = DateTime.now();
    final pending = _tasks.where((t) => t.status == 'pending' && t.executionTime.isBefore(now)).toList();

    for (var task in pending) {
      await _executeTask(task);
    }
  }

  Future<void> _executeTask(ScheduledTask task) async {
    // Update status to running
    final runningTask = task.copyWith(status: 'running');
    _updateTaskInList(runningTask);
    await DatabaseHelper.instance.updateScheduledTask(runningTask);

    try {
      // Get server details
      final server = await DatabaseHelper.instance.getServer(task.serverId);
      if (server == null) {
        throw Exception('Servidor no encontrado');
      }

      final sshService = SSHService();
      final connected = await sshService.connect(server);
      if (!connected) {
        throw Exception('Error de conexión SSH');
      }

      final result = await sshService.executeCommand(task.command);
      sshService.disconnect();

      final completedTask = runningTask.copyWith(
        status: 'completed',
        result: result,
      );
      _updateTaskInList(completedTask);
      await DatabaseHelper.instance.updateScheduledTask(completedTask);
    } catch (e) {
      final failedTask = runningTask.copyWith(
        status: 'failed',
        result: e.toString(),
      );
      _updateTaskInList(failedTask);
      await DatabaseHelper.instance.updateScheduledTask(failedTask);
    }
  }

  void _updateTaskInList(ScheduledTask task) {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      notifyListeners();
    }
  }

  Future<void> addTask(ScheduledTask task) async {
    final newTask = await DatabaseHelper.instance.createScheduledTask(task);
    _tasks.add(newTask);
    _tasks.sort((a, b) => a.executionTime.compareTo(b.executionTime));
    notifyListeners();
  }

  Future<void> deleteTask(int id) async {
    await DatabaseHelper.instance.deleteScheduledTask(id);
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  Future<void> clearCompleted() async {
    await DatabaseHelper.instance.clearCompletedTasks();
    _tasks.removeWhere((t) => t.status != 'pending');
    notifyListeners();
  }
}
