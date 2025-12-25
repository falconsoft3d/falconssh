import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/command.dart';
import '../providers/command_provider.dart';
import '../theme/app_theme.dart';

class CommandListScreen extends StatefulWidget {
  const CommandListScreen({super.key});

  @override
  State<CommandListScreen> createState() => _CommandListScreenState();
}

class _CommandListScreenState extends State<CommandListScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Comandos Reutilizables'),
        centerTitle: false,
      ),
      body: Consumer<CommandProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.commands.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.code,
                    size: 80,
                    color: isDark 
                        ? AppTheme.textSecondaryDark 
                        : AppTheme.textSecondaryLight,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay comandos guardados',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: isDark 
                          ? AppTheme.textSecondaryDark 
                          : AppTheme.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Crea comandos para ejecutarlos en tus servidores'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.commands.length,
            itemBuilder: (context, index) {
              final command = provider.commands[index];
              return _buildCommandCard(command, isDark);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCommandDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCommandCard(Command command, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isDark ? const Color(0xFF1F2937) : const Color(0xFFE2E8F0),
        ),
      ),
      child: ListTile(
        title: Text(
          command.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          command.content,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                (command.isFavorite == true) ? Icons.star : Icons.star_border,
                color: (command.isFavorite == true) ? Colors.amber : Colors.grey,
              ),
              onPressed: () => context.read<CommandProvider>().toggleFavorite(command),
            ),
            IconButton(
              icon: const Icon(Icons.edit, size: 20),
              onPressed: () => _showCommandDialog(context, command: command),
            ),
            IconButton(
              icon: const Icon(Icons.delete, size: 20, color: Colors.red),
              onPressed: () => _deleteCommand(command),
            ),
          ],
        ),
      ),
    );
  }

  void _showCommandDialog(BuildContext context, {Command? command}) {
    final nameController = TextEditingController(text: command?.name ?? '');
    // Split existing content into steps or start with one empty step
    final List<String> initialSteps = command?.content.split('\n').where((s) => s.isNotEmpty).toList() ?? [''];
    final List<TextEditingController> stepControllers = initialSteps.map((s) => TextEditingController(text: s)).toList();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(command == null ? 'Nuevo Comando Encadenado' : 'Editar Comando'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del grupo de comandos',
                      hintText: 'Ej: Despliegue Full Stack',
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('PASOS A EJECUTAR', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                      TextButton.icon(
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Añadir Paso'),
                        onPressed: () {
                          setDialogState(() {
                            stepControllers.add(TextEditingController());
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(stepControllers.length, (index) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                          child: Text('${index + 1}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: stepControllers[index],
                            decoration: InputDecoration(
                              hintText: 'Comando del paso ${index + 1}',
                              isDense: true,
                            ),
                            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                          ),
                        ),
                        if (stepControllers.length > 1)
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline, color: Colors.red, size: 20),
                            onPressed: () {
                              setDialogState(() {
                                stepControllers.removeAt(index);
                              });
                            },
                          ),
                      ],
                    ),
                  )),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameController.text.trim();
                final steps = stepControllers.map((c) => c.text.trim()).where((s) => s.isNotEmpty).join('\n');
                
                if (name.isNotEmpty && steps.isNotEmpty) {
                  if (command == null) {
                    context.read<CommandProvider>().addCommand(
                      Command(
                        name: name,
                        content: steps,
                        createdAt: DateTime.now(),
                      ),
                    );
                  } else {
                    context.read<CommandProvider>().updateCommand(
                      command.copyWith(
                        name: name,
                        content: steps,
                      ),
                    );
                  }
                  Navigator.pop(context);
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteCommand(Command command) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar comando'),
        content: Text('¿Deseas eliminar el comando "${command.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              context.read<CommandProvider>().deleteCommand(command.id!);
              Navigator.pop(context);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
