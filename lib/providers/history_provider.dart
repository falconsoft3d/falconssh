import 'package:flutter/material.dart';
import '../models/history_entry.dart';
import '../database/database_helper.dart';

class HistoryProvider with ChangeNotifier {
  List<HistoryEntry> _history = [];
  bool _isLoading = false;

  List<HistoryEntry> get history => _history;
  bool get isLoading => _isLoading;

  HistoryProvider() {
    loadHistory();
  }

  Future<void> loadHistory() async {
    _isLoading = true;
    notifyListeners();

    try {
      _history = await DatabaseHelper.instance.getAllHistory();
    } catch (e) {
      debugPrint('Error loading history: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addEntry(int serverId, String serverName) async {
    final entry = HistoryEntry(
      serverId: serverId,
      serverName: serverName,
      timestamp: DateTime.now(),
    );
    
    await DatabaseHelper.instance.createHistoryEntry(entry);
    // Reload history to keep it synced
    await loadHistory();
  }

  Future<void> clearHistory() async {
    await DatabaseHelper.instance.clearHistory();
    _history = [];
    notifyListeners();
  }
}
