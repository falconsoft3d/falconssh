import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/server.dart';
import '../models/command.dart';
import '../providers/server_provider.dart';
import '../providers/command_provider.dart';
import '../services/ssh_service.dart';
import '../theme/app_theme.dart';
import 'add_edit_server_screen.dart';
import 'ssh_terminal_screen.dart';
import 'ping_screen.dart';
import 'log_viewer_screen.dart';
import 'add_scheduled_task_screen.dart';
import 'file_editor_screen.dart';
import 'editable_files_config_screen.dart';
import 'logs_config_screen.dart';
import 'server_monitoring_screen.dart';
import '../providers/settings_provider.dart';

class ServerDetailScreen extends StatefulWidget {
  final Server server;

  const ServerDetailScreen({super.key, required this.server});

  @override
  State<ServerDetailScreen> createState() => _ServerDetailScreenState();
}

class _ServerDetailScreenState extends State<ServerDetailScreen> {
  Map<String, String>? _systemInfo;
  bool _isLoadingInfo = false;

  @override
  void initState() {
    super.initState();
    if (widget.server.isOnline) {
      _fetchSystemInfo();
    }
  }

  Future<void> _fetchSystemInfo() async {
    setState(() {
      _isLoadingInfo = true;
    });

    final ssh = SSHService();
    try {
      final success = await ssh.connect(widget.server);
      if (success) {
        final info = await ssh.getServerInfo();
        if (mounted) {
          setState(() {
            _systemInfo = info;
            _isLoadingInfo = false;
          });
          
          // Save updated info to database
          final updatedServer = widget.server.copyWith(
            diskInfo: info['disk'],
            ramInfo: info['ram'],
            diskAvailable: info['disk_avail'],
          );
          context.read<ServerProvider>().updateServer(updatedServer);
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoadingInfo = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingInfo = false;
        });
      }
    } finally {
      ssh.disconnect();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = context.watch<SettingsProvider>();
    final iconColor = AppTheme.iconColors[widget.server.iconColor] ?? AppTheme.iconColors['blue']!;
    final iconBgColor = isDark
        ? (AppTheme.iconBackgroundColorsDark[widget.server.iconColor] ?? 
           AppTheme.iconBackgroundColorsDark['blue']!)
        : (AppTheme.iconBackgroundColors[widget.server.iconColor] ?? 
           AppTheme.iconBackgroundColors['blue']!);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  (widget.server.isFavorite == true) ? Icons.star : Icons.star_border,
                  color: (widget.server.isFavorite == true) ? Colors.amber : null,
                ),
                onPressed: () {
                  context.read<ServerProvider>().toggleFavorite(widget.server);
                  Navigator.pop(context);
                },
              ),
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _navigateToEdit(context),
              ),
              PopupMenuButton(
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Eliminar', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) {
                  if (value == 'delete') {
                    _showDeleteDialog(context);
                  }
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      iconColor.withOpacity(0.1),
                      iconBgColor.withOpacity(0.05),
                    ],
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
                  child: Center(
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 10),
                          Stack(
                            children: [
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: iconBgColor.withOpacity(isDark ? 0.2 : 1.0),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Icon(
                                  _getIconData(widget.server.iconType),
                                  color: iconColor,
                                  size: 40,
                                ),
                              ),
                              Positioned(
                                bottom: 4,
                                right: 4,
                                child: Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: (widget.server.isOnline == true) 
                                        ? const Color(0xFF10B981) 
                                        : const Color(0xFF94A3B8),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isDark 
                                          ? AppTheme.backgroundDark 
                                          : AppTheme.backgroundLight,
                                      width: 3,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            widget.server.name,
                            style: Theme.of(context).textTheme.displayMedium,
                            textAlign: TextAlign.center,
                          ),
                          if (widget.server.category != null && widget.server.category!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
                                ),
                                child: Text(
                                  widget.server.category!.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryColor,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: widget.server.isOnline
                                  ? const Color(0xFF10B981).withOpacity(0.1)
                                  : const Color(0xFF94A3B8).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              widget.server.isOnline ? 'En línea' : 'Desconectado',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: widget.server.isOnline
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFF94A3B8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Restart Server Button
                  if (widget.server.isOnline)
                    _buildRestartButton(isDark),
                  
                  if (widget.server.isOnline)
                    const SizedBox(height: 16),
                  
                   // System Summary Card
                  _buildSystemSummary(isDark),
                  
                  const SizedBox(height: 16),

                  // Connection Details Card
                  _buildCard(
                    isDark,
                    'Detalles de Conexión',
                    [
                      _buildDetailRow(
                        context,
                        Icons.dns,
                        'Host',
                        settings.isPrivateMode && widget.server.host.isNotEmpty
                            ? widget.server.host.substring(0, widget.server.host.length > 3 ? 3 : 1).padRight(widget.server.host.length, '*')
                            : widget.server.host,
                        isDark,
                        copyable: true,
                        valueToCopy: widget.server.host,
                      ),
                      _buildDetailRow(
                        context,
                        Icons.numbers,
                        'Puerto',
                        widget.server.port.toString(),
                        isDark,
                      ),
                      _buildDetailRow(
                        context,
                        Icons.person,
                        'Usuario',
                        widget.server.username,
                        isDark,
                        copyable: true,
                      ),
                      if (widget.server.password != null)
                        _buildDetailRow(
                          context,
                          Icons.lock,
                          'Contraseña',
                          '••••••••',
                          isDark,
                        ),
                      if (widget.server.privateKey != null)
                        _buildDetailRow(
                          context,
                          Icons.key,
                          'Llave privada',
                          'Configurada',
                          isDark,
                        ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Description Card
                  if (widget.server.description != null && widget.server.description!.isNotEmpty)
                    _buildCard(
                      isDark,
                      'Descripción',
                      [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            widget.server.description!,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),

                  const SizedBox(height: 16),

                  // Favorite Commands Section
                  Consumer<CommandProvider>(
                    builder: (context, provider, child) {
                      final favorites = provider.favoriteCommands;
                      if (favorites.isEmpty) return const SizedBox.shrink();
                      
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildCard(
                          isDark,
                          'Comandos Favoritos',
                          [
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: favorites.map((command) {
                                  return ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => SSHTerminalScreen(
                                            server: widget.server,
                                            initialCommand: command.content,
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.star, size: 16, color: Colors.amber),
                                    label: Text(command.name),
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  _buildEditableFilesSection(context, isDark),

                  const SizedBox(height: 16),

                  // Actions
                  _buildCard(
                    isDark,
                    'Acciones',
                    [
                      _buildActionButton(
                        context,
                        Icons.terminal,
                        'Abrir Terminal',
                        AppTheme.primaryColor,
                        () => _openTerminal(context),
                        isDark,
                      ),

                      _buildActionButton(
                        context,
                        Icons.sensors_outlined,
                        'Realizar Ping',
                        Colors.orange,
                        () => _runPing(context),
                        isDark,
                      ),
                      _buildActionButton(
                        context,
                        Icons.refresh,
                        'Verificar Conexión',
                        const Color(0xFF10B981),
                        () => _testConnection(context),
                        isDark,
                      ),
                      _buildActionButton(
                        context,
                        Icons.alarm_add_outlined,
                        'Programar Acción',
                        Colors.blue,
                        () => _scheduleAction(context),
                        isDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildLogsSection(context, isDark),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openTerminal(context),
        icon: const Icon(Icons.terminal),
        label: const Text('Conectar'),
      ),
    );
  }

  Widget _buildSystemSummary(bool isDark) {
    if (!widget.server.isOnline) return const SizedBox.shrink();
    
    return _buildCard(
      isDark, 
      'Resumen del Sistema', 
      [
        if (_isLoadingInfo)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          )
        else if (_systemInfo == null || _systemInfo!.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text('No hay información disponible', style: TextStyle(color: Colors.grey)),
                TextButton.icon(
                  onPressed: _fetchSystemInfo, 
                  icon: const Icon(Icons.refresh), 
                  label: const Text('Reintentar')
                ),
              ],
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                _buildInfoItem(Icons.info_outline, 'Arquitectura', _systemInfo!['arch'] ?? 'N/A', isDark),
                _buildInfoItem(Icons.memory, 'CPU', _systemInfo!['cpu'] ?? 'N/A', isDark),
                _buildInfoItem(Icons.storage, 'RAM', _systemInfo!['ram'] ?? 'N/A', isDark),
                _buildInfoItem(Icons.pie_chart_outline, 'Espacio en Disco', _systemInfo!['disk'] ?? 'N/A', isDark),
                _buildInfoItem(Icons.access_time, 'Uptime', _systemInfo!['uptime'] ?? 'N/A', isDark),
                _buildInfoItem(Icons.settings_suggest, 'Sistema Operativo', _systemInfo!['os'] ?? 'N/A', isDark),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _openMonitoring(context),
                      icon: const Icon(Icons.show_chart, size: 18),
                      label: const Text('Ver Monitoreo en Tiempo Real'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
      ]
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.primaryColor.withOpacity(0.8)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(bool isDark, String title, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF1F2937) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppTheme.textDark : AppTheme.textLight,
                  ),
                ),
                if (title == 'Resumen del Sistema')
                  IconButton(
                    icon: const Icon(Icons.refresh, size: 18),
                    onPressed: _fetchSystemInfo,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    bool isDark, {
    bool copyable = false,
    String? valueToCopy,
  }) {
    return InkWell(
      onTap: copyable
          ? () {
              Clipboard.setData(ClipboardData(text: valueToCopy ?? value));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$label copiado'),
                  duration: const Duration(seconds: 1),
                ),
              );
            }
          : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isDark 
                  ? AppTheme.textSecondaryDark 
                  : AppTheme.textSecondaryLight,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark 
                          ? AppTheme.textSecondaryDark 
                          : AppTheme.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontFamily: copyable ? 'monospace' : null,
                      color: isDark ? AppTheme.textDark : AppTheme.textLight,
                    ),
                  ),
                ],
              ),
            ),
            if (copyable)
              Icon(
                Icons.copy,
                size: 16,
                color: isDark 
                    ? AppTheme.textSecondaryDark 
                    : AppTheme.textSecondaryLight,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
    bool isDark,
  ) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isDark ? AppTheme.textDark : AppTheme.textLight,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: isDark 
                  ? AppTheme.textSecondaryDark 
                  : AppTheme.textSecondaryLight,
            ),
          ],
        ),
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

  void _navigateToEdit(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditServerScreen(server: widget.server),
      ),
    ).then((_) {
      if (mounted) Navigator.pop(context);
    });
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar servidor'),
        content: Text('¿Estás seguro de que deseas eliminar "${widget.server.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              context.read<ServerProvider>().deleteServer(widget.server.id!);
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close detail screen
            },
            child: const Text(
              'Eliminar',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _openTerminal(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SSHTerminalScreen(server: widget.server),
      ),
    );
  }

  void _openMonitoring(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ServerMonitoringScreen(server: widget.server),
      ),
    );
  }

  Future<void> _testConnection(BuildContext context) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Verificando conexión...'),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final isConnected = await SSHService.testConnection(widget.server);
      
      if (!context.mounted) return;
      Navigator.pop(context); // Close loading dialog

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: [
              Icon(
                isConnected ? Icons.check_circle : Icons.error,
                color: isConnected ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 8),
              Text(isConnected ? 'Conexión exitosa' : 'Error de conexión'),
            ],
          ),
          content: Text(
            isConnected
                ? 'El servidor está accesible y responde correctamente.'
                : 'No se pudo conectar al servidor. Verifica la configuración.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cerrar'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context); // Close loading dialog
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _runPing(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PingScreen(server: widget.server),
      ),
    );
  }

  void _scheduleAction(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddScheduledTaskScreen(initialServer: widget.server),
      ),
    );
  }

  Widget _buildEditableFilesSection(BuildContext context, bool isDark) {
    final files = widget.server.editableFiles;
    
    return _buildCard(
      isDark,
      'Archivos Editables',
      [
        if (files.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  'No hay archivos configurados para editar.',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditableFilesConfigScreen(server: widget.server),
                    ),
                  ),
                  icon: const Icon(Icons.settings),
                  label: const Text('Configurar archivos'),
                ),
              ],
            ),
          )
        else
          Column(
            children: [
              ...files.map((file) => ListTile(
                dense: true,
                leading: const Icon(Icons.edit_note, color: Colors.blue),
                title: Text(file['name'] ?? 'Archivo'),
                subtitle: Text(
                  file['path'] ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
                ),
                trailing: const Icon(Icons.chevron_right, size: 20),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FileEditorScreen(
                        server: widget.server,
                        fileName: file['name'] ?? 'Archivo',
                        filePath: file['path'] ?? '',
                      ),
                    ),
                  );
                },
              )).toList(),
              const Divider(height: 1),
              TextButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditableFilesConfigScreen(server: widget.server),
                  ),
                ),
                icon: const Icon(Icons.settings, size: 16),
                label: const Text('Gestionar rutas', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildLogsSection(BuildContext context, bool isDark) {
    final logs = widget.server.logs;
    
    return _buildCard(
      isDark,
      'Logs en Tiempo Real',
      [
        if (logs.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  'No hay logs configurados.',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LogsConfigScreen(server: widget.server),
                    ),
                  ),
                  icon: const Icon(Icons.settings),
                  label: const Text('Configurar logs'),
                ),
              ],
            ),
          )
        else
          Column(
            children: [
              ...logs.map((log) => ListTile(
                dense: true,
                visualDensity: VisualDensity.compact,
                leading: const Icon(Icons.receipt_long, color: AppTheme.primaryColor),
                title: Text(log['name'] ?? 'Log'),
                subtitle: Text(
                  log['path'] ?? log['command'] ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                ),
                trailing: const Icon(Icons.chevron_right, size: 20),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LogViewerScreen(
                        server: widget.server,
                        logName: log['name'] ?? 'Log',
                        logCommand: log['command'] ?? (log['path'] != null ? 'tail -200f ${log['path']}' : ''),
                      ),
                    ),
                  );
                },
              )).toList(),
              const Divider(height: 1),
              TextButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LogsConfigScreen(server: widget.server),
                  ),
                ),
                icon: const Icon(Icons.settings, size: 16),
                label: const Text('Gestionar logs', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildRestartButton(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showRestartDialog(),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.restart_alt,
                    color: Color(0xFFEF4444),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Reiniciar Servidor',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Reiniciar el servidor remotamente',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showRestartDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning, color: Color(0xFFEF4444)),
              SizedBox(width: 12),
              Text('Confirmar Reinicio'),
            ],
          ),
          content: const Text(
            '¿Estás seguro que deseas reiniciar el servidor? Esta acción puede interrumpir servicios en ejecución.',
            style: TextStyle(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _restartServer();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                foregroundColor: Colors.white,
              ),
              child: const Text('Reiniciar'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _restartServer() async {
    final ssh = SSHService();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 20),
            Text('Reiniciando servidor...'),
          ],
        ),
      ),
    );

    try {
      final success = await ssh.connect(widget.server);
      if (success) {
        await ssh.executeCommand('sudo reboot');
        
        if (mounted) {
          Navigator.pop(context); // Close loading dialog
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Comando de reinicio enviado correctamente'),
              backgroundColor: Color(0xFF10B981),
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        if (mounted) {
          Navigator.pop(context); // Close loading dialog
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error al conectar con el servidor'),
              backgroundColor: Color(0xFFEF4444),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    } finally {
      ssh.disconnect();
    }
  }
}
