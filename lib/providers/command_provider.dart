import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/command.dart';

class CommandProvider with ChangeNotifier {
  List<Command> _commands = [];
  bool _isLoading = false;

  List<Command> get commands => _commands;
  bool get isLoading => _isLoading;

  CommandProvider() {
    loadCommands();
  }

  Future<void> loadCommands() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _commands = await DatabaseHelper.instance.getAllCommands();
    } catch (e) {
      debugPrint('Error loading commands: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addCommand(Command command) async {
    final newCommand = await DatabaseHelper.instance.createCommand(command);
    _commands.insert(0, newCommand);
    notifyListeners();
  }

  Future<void> updateCommand(Command command) async {
    await DatabaseHelper.instance.updateCommand(command);
    final index = _commands.indexWhere((c) => c.id == command.id);
    if (index != -1) {
      _commands[index] = command;
      notifyListeners();
    }
  }

  List<Command> get favoriteCommands => _commands.where((c) => c.isFavorite == true).toList();

  Future<void> toggleFavorite(Command command) async {
    final updatedCommand = command.copyWith(isFavorite: !command.isFavorite);
    await updateCommand(updatedCommand);
  }

  Future<void> deleteCommand(int id) async {
    await DatabaseHelper.instance.deleteCommand(id);
    _commands.removeWhere((c) => c.id == id);
    notifyListeners();
  }
}
