import 'dart:async';
import 'package:flutter/material.dart';
import 'package:xterm/xterm.dart';
import '../models/server.dart';
import '../models/command.dart';
import '../providers/command_provider.dart';
import '../providers/history_provider.dart';
import '../services/ssh_service.dart';
import '../theme/app_theme.dart';
import 'package:provider/provider.dart';

class SSHTerminalScreen extends StatefulWidget {
  final Server server;
  final String? initialCommand;

  const SSHTerminalScreen({
    super.key, 
    required this.server,
    this.initialCommand,
  });

  @override
  State<SSHTerminalScreen> createState() => _SSHTerminalScreenState();
}

class _SSHTerminalScreenState extends State<SSHTerminalScreen> {
  final SSHService _sshService = SSHService();
  final Terminal _terminal = Terminal(
    maxLines: 10000,
  );
  
  bool _isConnecting = true;
  bool _isConnected = false;
  String _errorMessage = '';
  StreamSubscription? _outputSubscription;
  StreamSubscription? _errorSubscription;

  @override
  void initState() {
    super.initState();
    _connectToServer();
    
    // Register history entry
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HistoryProvider>().addEntry(widget.server.id!, widget.server.name);
    });
  }

  @override
  void dispose() {
    _outputSubscription?.cancel();
    _errorSubscription?.cancel();
    _sshService.disconnect();
    super.dispose();
  }

  Future<void> _connectToServer() async {
    setState(() {
      _isConnecting = true;
      _errorMessage = '';
    });

    _terminal.write('Conectando a ${widget.server.name}...\r\n');
    _terminal.write('Host: ${widget.server.host}:${widget.server.port}\r\n');
    _terminal.write('Usuario: ${widget.server.username}\r\n\r\n');

    try {
      final connected = await _sshService.connect(widget.server);
      
      if (connected) {
        _terminal.write('✓ Conexión establecida\r\n\r\n');
        
        // Start shell session
        await _sshService.startShell();
        
        // Listen to output
        _outputSubscription = _sshService.shellOutput.listen(
          (data) {
            _terminal.write(data);
          },
          onError: (error) {
            _terminal.write('\r\n[Error: $error]\r\n');
          },
        );

        // Listen to errors
        _errorSubscription = _sshService.shellError.listen(
          (data) {
            _terminal.write(data);
          },
        );

        // Handle terminal input
        _terminal.onOutput = (data) {
          _sshService.sendInput(data);
        };

        setState(() {
          _isConnected = true;
          _isConnecting = false;
        });

        // Execute initial command if provided
        if (widget.initialCommand != null) {
          // Small delay to ensure shell is ready
          Future.delayed(const Duration(milliseconds: 500), () {
            _executeSavedCommand(widget.initialCommand!);
          });
        }
      } else {
        throw Exception('No se pudo establecer la conexión');
      }
    } catch (e) {
      _terminal.write('✗ Error de conexión: $e\r\n');
      setState(() {
        _isConnecting = false;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.server.name),
            Text(
              '${widget.server.username}@${widget.server.host}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          if (_isConnected)
            IconButton(
              icon: const Icon(Icons.code),
              onPressed: _showSavedCommands,
              tooltip: 'Comandos guardados',
            ),
          if (_isConnected)
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: _showServerInfo,
              tooltip: 'Información del servidor',
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isConnecting ? null : _reconnect,
            tooltip: 'Reconectar',
          ),
        ],
      ),
      body: _buildBody(isDark),
    );
  }

  Widget _buildBody(bool isDark) {
    if (_isConnecting) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Conectando a ${widget.server.name}...',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      );
    }

    if (!_isConnected && _errorMessage.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                'Error de conexión',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isDark 
                      ? AppTheme.textSecondaryDark 
                      : AppTheme.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _reconnect,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFFAFAFA),
      child: SafeArea(
        child: TerminalView(
          _terminal,
          theme: TerminalTheme(
            cursor: isDark ? Colors.white : Colors.black,
            selection: AppTheme.primaryColor.withOpacity(0.3),
            searchHitBackground: AppTheme.primaryColor.withOpacity(0.5),
            searchHitBackgroundCurrent: AppTheme.primaryColor.withOpacity(0.7),
            searchHitForeground: Colors.white,
            foreground: isDark ? Colors.white : Colors.black,
            background: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFFAFAFA),
            black: isDark ? const Color(0xFF000000) : const Color(0xFF2E3436),
            red: const Color(0xFFCC0000),
            green: const Color(0xFF4E9A06),
            yellow: const Color(0xFFC4A000),
            blue: const Color(0xFF3465A4),
            magenta: const Color(0xFF75507B),
            cyan: const Color(0xFF06989A),
            white: isDark ? const Color(0xFFD3D7CF) : const Color(0xFFFFFFFF),
            brightBlack: const Color(0xFF555753),
            brightRed: const Color(0xFFEF2929),
            brightGreen: const Color(0xFF8AE234),
            brightYellow: const Color(0xFFFCE94F),
            brightBlue: const Color(0xFF729FCF),
            brightMagenta: const Color(0xFFAD7FA8),
            brightCyan: const Color(0xFF34E2E2),
            brightWhite: const Color(0xFFEEEEEC),
          ),
          textStyle: const TerminalStyle(
            fontSize: 14,
            fontFamily: 'Courier',
          ),
          autofocus: true,
          backgroundOpacity: 1.0,
        ),
      ),
    );
  }

  void _reconnect() {
    _terminal.write('\r\n--- Reconectando ---\r\n\r\n');
    _connectToServer();
  }

  Future<void> _showServerInfo() async {
    try {
      final info = await _sshService.getServerInfo();
      
      if (!mounted) return;

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Información del Servidor'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoRow('Hostname', info['hostname'] ?? 'N/A'),
              const SizedBox(height: 8),
              _buildInfoRow('Sistema', info['os'] ?? 'N/A'),
              const SizedBox(height: 8),
              _buildInfoRow('Uptime', info['uptime'] ?? 'N/A'),
            ],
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
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al obtener información: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _showSavedCommands() async {
    final provider = context.read<CommandProvider>();
    final favorites = provider.favoriteCommands;
    final otherCommands = provider.commands.where((c) => c.isFavorite != true).toList();
    
    if (provider.commands.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay comandos guardados')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Text(
                'Ejecutar comando',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  if (favorites.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                      child: Text('FAVORITOS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.amber)),
                    ),
                    ...favorites.map((command) => _buildCommandTile(command)),
                    const Divider(),
                  ],
                  if (otherCommands.isNotEmpty) ...[
                    if (favorites.isNotEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                        child: Text('OTROS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                      ),
                    ...otherCommands.map((command) => _buildCommandTile(command)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommandTile(Command command) {
    return ListTile(
      leading: Icon(
        command.isFavorite ? Icons.star : Icons.play_arrow, 
        color: command.isFavorite ? Colors.amber : AppTheme.primaryColor
      ),
      title: Text(command.name),
      subtitle: Text(command.content, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: () {
        Navigator.pop(context);
        _executeSavedCommand(command.content);
      },
    );
  }

  void _executeSavedCommand(String content) {
    // Append newline to execute the command immediately
    final commandWithNewline = content.endsWith('\n') ? content : '$content\n';
    _sshService.sendInput(commandWithNewline);
    
    // Also write it to terminal so the user sees what was sent
    // _terminal.write('\r\n> $content\r\n');
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }
}
