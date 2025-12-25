import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/server.dart';
import '../providers/server_provider.dart';
import '../theme/app_theme.dart';

class AddEditServerScreen extends StatefulWidget {
  final Server? server;

  const AddEditServerScreen({super.key, this.server});

  @override
  State<AddEditServerScreen> createState() => _AddEditServerScreenState();
}

class _AddEditServerScreenState extends State<AddEditServerScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _hostController;
  late TextEditingController _portController;
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;
  late TextEditingController _descriptionController;
  late TextEditingController _categoryController;
  List<TextEditingController> _logNameControllers = [];
  List<TextEditingController> _logCommandControllers = [];
  
  String _selectedIconType = 'dns';
  String _selectedIconColor = 'blue';
  bool _isFavorite = false;
  bool _isOnline = false;
  bool _usePassword = true;

  final List<Map<String, dynamic>> _iconTypes = [
    {'value': 'dns', 'icon': Icons.dns, 'label': 'Servidor'},
    {'value': 'home_iot_device', 'icon': Icons.router, 'label': 'Router'},
    {'value': 'storage', 'icon': Icons.storage, 'label': 'Almacenamiento'},
    {'value': 'cloud_queue', 'icon': Icons.cloud_queue, 'label': 'Nube'},
    {'value': 'database', 'icon': Icons.storage, 'label': 'Base de datos'},
  ];

  final List<Map<String, dynamic>> _iconColors = [
    {'value': 'blue', 'color': AppTheme.iconColors['blue']!, 'label': 'Azul'},
    {'value': 'purple', 'color': AppTheme.iconColors['purple']!, 'label': 'Morado'},
    {'value': 'orange', 'color': AppTheme.iconColors['orange']!, 'label': 'Naranja'},
    {'value': 'indigo', 'color': AppTheme.iconColors['indigo']!, 'label': 'Índigo'},
    {'value': 'green', 'color': AppTheme.iconColors['green']!, 'label': 'Verde'},
    {'value': 'red', 'color': AppTheme.iconColors['red']!, 'label': 'Rojo'},
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.server?.name ?? '');
    _hostController = TextEditingController(text: widget.server?.host ?? '');
    _portController = TextEditingController(
      text: widget.server?.port.toString() ?? '22',
    );
    _usernameController = TextEditingController(
      text: widget.server?.username ?? '',
    );
    _passwordController = TextEditingController(
      text: widget.server?.password ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.server?.description ?? '',
    );
    _categoryController = TextEditingController(
      text: widget.server?.category ?? '',
    );
    
    if (widget.server != null) {
      _selectedIconType = widget.server!.iconType;
      _selectedIconColor = widget.server!.iconColor;
      _isFavorite = widget.server!.isFavorite;
      _isOnline = widget.server!.isOnline;
      _usePassword = widget.server!.password != null;
      
      // Initialize logs
      final logs = widget.server!.logs;
      for (var log in logs) {
        _logNameControllers.add(TextEditingController(text: log['name']));
        _logCommandControllers.add(TextEditingController(text: log['command']));
      }
    }
    
    if (_logNameControllers.isEmpty) {
      _addLogField();
    }
  }

  void _addLogField() {
    setState(() {
      _logNameControllers.add(TextEditingController());
      _logCommandControllers.add(TextEditingController());
    });
  }

  void _removeLogField(int index) {
    setState(() {
      _logNameControllers[index].dispose();
      _logCommandControllers[index].dispose();
      _logNameControllers.removeAt(index);
      _logCommandControllers.removeAt(index);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hostController.dispose();
    _portController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    for (var controller in _logNameControllers) {
      controller.dispose();
    }
    for (var controller in _logCommandControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEditing = widget.server != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Servidor' : 'Nuevo Servidor'),
        actions: [
          TextButton(
            onPressed: _saveServer,
            child: const Text('Guardar'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Icon Preview
            Center(
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: (isDark
                      ? AppTheme.iconBackgroundColorsDark[_selectedIconColor]
                      : AppTheme.iconBackgroundColors[_selectedIconColor])
                      ?.withOpacity(isDark ? 0.2 : 1.0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  _getIconData(_selectedIconType),
                  color: AppTheme.iconColors[_selectedIconColor],
                  size: 40,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Basic Information
            _buildSectionTitle('Información Básica', isDark),
            const SizedBox(height: 12),
            
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                hintText: 'Mi Servidor',
                prefixIcon: Icon(Icons.label),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingresa un nombre';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _categoryController,
              decoration: const InputDecoration(
                labelText: 'Categoría',
                hintText: 'Producción, Test, Web...',
                prefixIcon: Icon(Icons.category),
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _hostController,
              decoration: const InputDecoration(
                labelText: 'Host / IP',
                hintText: '192.168.1.100',
                prefixIcon: Icon(Icons.dns),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingresa un host';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _portController,
              decoration: const InputDecoration(
                labelText: 'Puerto',
                hintText: '22',
                prefixIcon: Icon(Icons.numbers),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingresa un puerto';
                }
                final port = int.tryParse(value);
                if (port == null || port < 1 || port > 65535) {
                  return 'Puerto inválido';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Authentication
            _buildSectionTitle('Autenticación', isDark),
            const SizedBox(height: 12),

            TextFormField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Usuario',
                hintText: 'root',
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingresa un usuario';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            SwitchListTile(
              title: const Text('Usar contraseña'),
              subtitle: Text(_usePassword 
                  ? 'Autenticación con contraseña' 
                  : 'Autenticación con llave privada'),
              value: _usePassword,
              onChanged: (value) {
                setState(() {
                  _usePassword = value;
                });
              },
            ),
            const SizedBox(height: 8),

            if (_usePassword)
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  hintText: '••••••••',
                  prefixIcon: Icon(Icons.lock),
                ),
                obscureText: true,
              ),
            const SizedBox(height: 24),

            // Appearance
            _buildSectionTitle('Apariencia', isDark),
            const SizedBox(height: 12),

            // Icon Type
            const Text('Tipo de icono', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _iconTypes.map((iconType) {
                final isSelected = _selectedIconType == iconType['value'];
                return ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        iconType['icon'] as IconData,
                        size: 18,
                        color: isSelected 
                            ? Colors.white 
                            : (isDark 
                                ? AppTheme.textDark 
                                : AppTheme.textLight),
                      ),
                      const SizedBox(width: 4),
                      Text(iconType['label'] as String),
                    ],
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedIconType = iconType['value'] as String;
                      });
                    }
                  },
                  selectedColor: AppTheme.primaryColor,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Icon Color
            const Text('Color del icono', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _iconColors.map((colorOption) {
                final isSelected = _selectedIconColor == colorOption['value'];
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedIconColor = colorOption['value'] as String;
                    });
                  },
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: colorOption['color'] as Color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected 
                            ? AppTheme.primaryColor 
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Options
            _buildSectionTitle('Opciones', isDark),
            const SizedBox(height: 12),

            SwitchListTile(
              title: const Text('Favorito'),
              subtitle: const Text('Mostrar en la sección de favoritos'),
              value: _isFavorite,
              onChanged: (value) {
                setState(() {
                  _isFavorite = value;
                });
              },
            ),

            SwitchListTile(
              title: const Text('Estado en línea'),
              subtitle: const Text('Marcar como servidor activo'),
              value: _isOnline,
              onChanged: (value) {
                setState(() {
                  _isOnline = value;
                });
              },
            ),
            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                hintText: 'Notas sobre este servidor...',
                prefixIcon: Icon(Icons.description),
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            // Logs Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionTitle('Logs Remotos', isDark),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, color: AppTheme.primaryColor),
                  onPressed: _addLogField,
                ),
              ],
            ),
            const Text(
              'Configura comandos para ver logs (ej: tail -f /var/log/syslog)',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),

            ...List.generate(_logNameControllers.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _logNameControllers[index],
                                decoration: const InputDecoration(
                                  labelText: 'Nombre del Log (ej: Syslog)',
                                  isDense: true,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                              onPressed: () => _removeLogField(index),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _logCommandControllers[index],
                          decoration: const InputDecoration(
                            labelText: 'Comando (ej: tail -f /var/log/syslog)',
                            isDense: true,
                          ),
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: isDark ? AppTheme.textDark : AppTheme.textLight,
      ),
    );
  }

  IconData _getIconData(String iconType) {
    switch (iconType) {
      case 'dns':
        return Icons.dns;
      case 'home_iot_device':
        return Icons.router;
      case 'storage':
        return Icons.storage;
      case 'cloud_queue':
        return Icons.cloud_queue;
      case 'database':
        return Icons.storage;
      default:
        return Icons.dns;
    }
  }

  String? _getLogsJson() {
    final List<Map<String, String>> logs = [];
    for (var i = 0; i < _logNameControllers.length; i++) {
      final name = _logNameControllers[i].text.trim();
      final command = _logCommandControllers[i].text.trim();
      if (name.isNotEmpty && command.isNotEmpty) {
        logs.add({'name': name, 'command': command});
      }
    }
    return logs.isEmpty ? null : jsonEncode(logs);
  }

  void _saveServer() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final server = Server(
      id: widget.server?.id,
      name: _nameController.text,
      host: _hostController.text,
      port: int.parse(_portController.text),
      username: _usernameController.text,
      password: _usePassword ? _passwordController.text : null,
      isFavorite: _isFavorite,
      iconType: _selectedIconType,
      iconColor: _selectedIconColor,
      isOnline: _isOnline,
      description: _descriptionController.text.isEmpty 
          ? null 
          : _descriptionController.text,
      category: _categoryController.text.isEmpty 
          ? null 
          : _categoryController.text,
      logsJson: _getLogsJson(),
      createdAt: widget.server?.createdAt,
    );

    try {
      if (widget.server == null) {
        await context.read<ServerProvider>().addServer(server);
      } else {
        await context.read<ServerProvider>().updateServer(server);
      }
      
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.server == null 
                  ? 'Servidor agregado' 
                  : 'Servidor actualizado',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
