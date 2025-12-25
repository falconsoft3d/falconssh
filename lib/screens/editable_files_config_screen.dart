import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/server.dart';
import '../providers/server_provider.dart';
import '../theme/app_theme.dart';

class EditableFilesConfigScreen extends StatefulWidget {
  final Server server;

  const EditableFilesConfigScreen({super.key, required this.server});

  @override
  State<EditableFilesConfigScreen> createState() => _EditableFilesConfigScreenState();
}

class _EditableFilesConfigScreenState extends State<EditableFilesConfigScreen> {
  late List<Map<String, String>> _files;

  @override
  void initState() {
    super.initState();
    _files = List.from(widget.server.editableFiles);
  }

  void _saveChanges() {
    final updatedServer = widget.server.copyWith(
      editableFilesJson: jsonEncode(_files),
    );
    context.read<ServerProvider>().updateServer(updatedServer);
    Navigator.pop(context);
  }

  void _addFile() {
    final nameController = TextEditingController();
    final pathController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Agregar Archivo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre Visual (ej: Nginx Config)',
                hintText: 'Configuración Web',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: pathController,
              decoration: const InputDecoration(
                labelText: 'Ruta Absoluta',
                hintText: '/etc/nginx/nginx.conf',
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
                  _files.add({
                    'name': nameController.text,
                    'path': pathController.text,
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

  void _removeFile(int index) {
    setState(() {
      _files.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurar Archivos'),
        actions: [
          TextButton(
            onPressed: _saveChanges,
            child: const Text('Guardar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: _files.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.file_copy_outlined, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  const Text(
                    'No hay archivos configurados',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _addFile,
                    icon: const Icon(Icons.add),
                    label: const Text('Configurar primer archivo'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _files.length,
              itemBuilder: (context, index) {
                final file = _files[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppTheme.primaryColor,
                      child: Icon(Icons.description, color: Colors.white, size: 20),
                    ),
                    title: Text(file['name'] ?? ''),
                    subtitle: Text(
                      file['path'] ?? '',
                      style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => _removeFile(index),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: _files.isNotEmpty
          ? FloatingActionButton(
              onPressed: _addFile,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
