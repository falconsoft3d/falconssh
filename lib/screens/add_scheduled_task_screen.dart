import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/server.dart';
import '../models/scheduled_task.dart';
import '../providers/server_provider.dart';
import '../providers/scheduled_task_provider.dart';
import '../theme/app_theme.dart';

class AddScheduledTaskScreen extends StatefulWidget {
  final Server? initialServer;
  const AddScheduledTaskScreen({super.key, this.initialServer});

  @override
  State<AddScheduledTaskScreen> createState() => _AddScheduledTaskScreenState();
}

class _AddScheduledTaskScreenState extends State<AddScheduledTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final List<TextEditingController> _commandControllers = [TextEditingController()];
  Server? _selectedServer;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  int _delayHours = 0;
  int _delayMinutes = 0;
  bool _useDelay = true;

  @override
  void initState() {
    super.initState();
    _selectedServer = widget.initialServer;
    // Set default execution time to 1 hour from now
    final inOneHour = DateTime.now().add(const Duration(hours: 1));
    _selectedDate = inOneHour;
    _selectedTime = TimeOfDay.fromDateTime(inOneHour);
    _delayHours = 1;
  }

  @override
  void dispose() {
    for (var controller in _commandControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addCommandField() {
    setState(() {
      _commandControllers.add(TextEditingController());
    });
  }

  void _removeCommandField(int index) {
    if (_commandControllers.length > 1) {
      setState(() {
        _commandControllers[index].dispose();
        _commandControllers.removeAt(index);
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _saveTask() {
    if (!_formKey.currentState!.validate() || _selectedServer == null) {
      if (_selectedServer == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor selecciona un servidor')),
        );
      }
      return;
    }

    DateTime executionTime;
    if (_useDelay) {
      executionTime = DateTime.now().add(Duration(hours: _delayHours, minutes: _delayMinutes));
    } else {
      executionTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );
    }

    if (executionTime.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La hora de ejecución debe ser en el futuro')),
      );
      return;
    }

    // Crear una tarea por cada comando
    final taskProvider = context.read<ScheduledTaskProvider>();
    int tasksCreated = 0;
    
    for (var controller in _commandControllers) {
      if (controller.text.trim().isNotEmpty) {
        final task = ScheduledTask(
          serverId: _selectedServer!.id!,
          serverName: _selectedServer!.name,
          command: controller.text.trim(),
          executionTime: executionTime,
        );
        taskProvider.addTask(task);
        tasksCreated++;
      }
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$tasksCreated tarea${tasksCreated > 1 ? 's' : ''} programada${tasksCreated > 1 ? 's' : ''} con éxito')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final servers = context.watch<ServerProvider>().servers;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Programar Acción'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('PASO 1: Selecciona el Servidor', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
            const SizedBox(height: 8),
            DropdownButtonFormField<Server>(
              value: _selectedServer,
              hint: const Text('Seleccionar servidor'),
              items: servers.map((s) => DropdownMenuItem(value: s, child: Text(s.name))).toList(),
              onChanged: (val) => setState(() => _selectedServer = val),
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),

            const Text('PASO 2: Escribe el Comando', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
            const SizedBox(height: 8),
            
            // Lista de comandos
            ..._commandControllers.asMap().entries.map((entry) {
              final index = entry.key;
              final controller = entry.value;
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: controller,
                        decoration: InputDecoration(
                          hintText: 'ej: reboot, service nginx restart...',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.code),
                          labelText: _commandControllers.length > 1 ? 'Comando ${index + 1}' : null,
                        ),
                        validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_commandControllers.length > 1)
                      IconButton(
                        icon: const Icon(Icons.remove_circle, color: Colors.red),
                        onPressed: () => _removeCommandField(index),
                        tooltip: 'Eliminar comando',
                      ),
                  ],
                ),
              );
            }).toList(),
            
            // Botón para agregar más comandos
            OutlinedButton.icon(
              onPressed: _addCommandField,
              icon: const Icon(Icons.add),
              label: const Text('Agregar otro comando'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryColor,
              ),
            ),
            
            const SizedBox(height: 24),

            const Text('PASO 3: ¿Cuándo ejecutar?', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  RadioListTile<bool>(
                    title: const Text('En un tiempo determinado (Delay)'),
                    value: true,
                    groupValue: _useDelay,
                    onChanged: (v) => setState(() => _useDelay = v!),
                  ),
                  if (_useDelay)
                    Padding(
                      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildNumberInput('Horas', _delayHours, (v) => setState(() => _delayHours = v)),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildNumberInput('Minutos', _delayMinutes, (v) => setState(() => _delayMinutes = v)),
                          ),
                        ],
                      ),
                    ),
                  RadioListTile<bool>(
                    title: const Text('A una hora específica'),
                    value: false,
                    groupValue: _useDelay,
                    onChanged: (v) => setState(() => _useDelay = v!),
                  ),
                  if (!_useDelay)
                    Padding(
                      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _pickDate,
                              icon: const Icon(Icons.calendar_today),
                              label: Text('${_selectedDate.day}/${_selectedDate.month}'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _pickTime,
                              icon: const Icon(Icons.access_time),
                              label: Text(_selectedTime.format(context)),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _saveTask,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('PROGRAMAR TAREA', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberInput(String label, int value, Function(int) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Row(
          children: [
            IconButton(onPressed: () => onChanged(value > 0 ? value - 1 : 0), icon: const Icon(Icons.remove_circle_outline)),
            Text('$value', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            IconButton(onPressed: () => onChanged(value + 1), icon: const Icon(Icons.add_circle_outline)),
          ],
        ),
      ],
    );
  }
}
