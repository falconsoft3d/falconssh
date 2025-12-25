import 'package:flutter/material.dart';
import '../models/server.dart';
import '../database/database_helper.dart';
import '../services/ssh_service.dart';

class ServerProvider extends ChangeNotifier {
  List<Server> _servers = [];
  List<Server> _filteredServers = [];
   String _searchQuery = '';
   bool _isLoading = false;
   bool _isMassivePinging = false;
   String? _selectedCategory;
 
   List<Server> get servers => _filteredServers;
   List<Server> get favoriteServers =>
       _filteredServers.where((s) => s.isFavorite == true).toList();
   List<Server> get allServers =>
       _filteredServers.where((s) => s.isFavorite != true).toList();
   bool get isLoading => _isLoading;
   bool get isMassivePinging => _isMassivePinging;
   String get searchQuery => _searchQuery;
   String? get selectedCategory => _selectedCategory;

   List<String> get categories {
     final cats = _servers
         .map((s) => s.category)
         .where((c) => c != null && c.isNotEmpty)
         .map((c) => c!)
         .toSet()
         .toList();
     cats.sort();
     return cats;
   }

  ServerProvider() {
    loadServers();
  }

  Future<void> loadServers() async {
    _isLoading = true;
    notifyListeners();

    try {
      _servers = await DatabaseHelper.instance.getAllServers();
      _applyFilter();
    } catch (e) {
      debugPrint('Error loading servers: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _applyFilter() {
    _filteredServers = _servers.where((server) {
      // Filter by Search Query
      bool matchesSearch = true;
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        matchesSearch = server.name.toLowerCase().contains(query) ||
            server.host.toLowerCase().contains(query) ||
            server.username.toLowerCase().contains(query);
      }

      // Filter by Category
      bool matchesCategory = true;
      if (_selectedCategory != null) {
        matchesCategory = server.category == _selectedCategory;
      }

      return matchesSearch && matchesCategory;
    }).toList();
  }

  void selectCategory(String? category) {
    _selectedCategory = category;
    _applyFilter();
    notifyListeners();
  }

  void searchServers(String query) {
    _searchQuery = query;
    _applyFilter();
    notifyListeners();
  }

  Future<void> addServer(Server server) async {
    try {
      final newServer = await DatabaseHelper.instance.createServer(server);
      _servers.add(newServer);
      _applyFilter();
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding server: $e');
      rethrow;
    }
  }

  Future<void> updateServer(Server server) async {
    try {
      await DatabaseHelper.instance.updateServer(server);
      final index = _servers.indexWhere((s) => s.id == server.id);
      if (index != -1) {
        _servers[index] = server;
        _applyFilter();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating server: $e');
      rethrow;
    }
  }

  Future<void> deleteServer(int id) async {
    try {
      await DatabaseHelper.instance.deleteServer(id);
      _servers.removeWhere((s) => s.id == id);
      _applyFilter();
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting server: $e');
      rethrow;
    }
  }

   Future<void> toggleFavorite(Server server) async {
     final updatedServer = server.copyWith(isFavorite: !server.isFavorite);
     await updateServer(updatedServer);
   }
 
   Future<void> checkAllServersPing() async {
     if (_isMassivePinging) return;
     
     _isMassivePinging = true;
     notifyListeners();
 
     try {
       final List<Future<void>> pingTasks = [];
       
       for (var i = 0; i < _servers.length; i++) {
         final server = _servers[i];
         pingTasks.add(() async {
           final latency = await SSHService.pingServer(server.host, server.port);
           final updatedServer = server.copyWith(isOnline: latency != null);
           
           // Update in local state
           final index = _servers.indexWhere((s) => s.id == server.id);
           if (index != -1) {
             _servers[index] = updatedServer;
           }
           
           // Update in database silently
           await DatabaseHelper.instance.updateServer(updatedServer);
         }());
       }
 
       await Future.wait(pingTasks);
       _applyFilter();
     } catch (e) {
       debugPrint('Error in massive ping: $e');
     } finally {
       _isMassivePinging = false;
       notifyListeners();
     }
   }
 }
