import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/server.dart';
import '../providers/server_provider.dart';
import '../theme/app_theme.dart';

class LogsConfigScreen extends StatefulWidget {
  final Server server;

  const LogsConfigScreen({super.key, required this.server});

  @override
  State<LogsConfigScreen> createState() => _LogsConfigScreenState();
}

class _LogsConfigScreenState extends State<LogsConfigScreen> {
  late List<Map<String, String>> _logs;

  @override
  void initState() {
    super.initState();
    _logs = List.from(widget.server.logs);
  }

  void _saveChanges() {
    final updatedServer = widget.server.copyWith(
      logsJson: jsonEncode(_logs),
    );
    context.read<ServerProvider>().updateServer(updatedServer);
    Navigator.pop(context);
  }

  void _addLog() {
    final nameController = TextEditingController();
    final pathController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Configurar Log'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre Visual (ej: Nginx Access)',
                hintText: 'Acceso Web',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: pathController,
              decoration: const InputDecoration(
                labelText: 'Ruta del archivo (ej: /var/log/nginx/access.log)',
                hintText: '/var/log/syslog',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty && pathController.text.isNotEmpty) {
                setState(() {
                  _logs.add({
                    'name': nameController.text,
                    'path': pathController.text,
                    'command': 'tail -200f ${pathController.text}',
                  });
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }

  void _removeLog(int index) {
    setState(() {
      _logs.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurar Logs'),
        actions: [
          TextButton(
            onPressed: _saveChanges,
            child: const Text('Guardar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: _logs.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  const Text(
                    'No hay logs configurados',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _addLog,
                    icon: const Icon(Icons.add),
                    label: const Text('Configurar primer log'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _logs.length,
              itemBuilder: (context, index) {
                final log = _logs[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.orange,
                      child: Icon(Icons.description, color: Colors.white, size: 20),
                    ),
                    title: Text(log['name'] ?? ''),
                    subtitle: Text(
                      log['path'] ?? log['command'] ?? '',
                      style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => _removeLog(index),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: _logs.isNotEmpty
          ? FloatingActionButton(
              onPressed: _addLog,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
