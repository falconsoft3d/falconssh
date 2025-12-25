import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/server.dart';
import '../services/ssh_service.dart';
import '../theme/app_theme.dart';

class LogViewerScreen extends StatefulWidget {
  final Server server;
  final String logName;
  final String logCommand;

  const LogViewerScreen({
    super.key,
    required this.server,
    required this.logName,
    required this.logCommand,
  });

  @override
  State<LogViewerScreen> createState() => _LogViewerScreenState();
}

class _LogViewerScreenState extends State<LogViewerScreen> {
  final SSHService _sshService = SSHService();
  final List<String> _logLines = [];
  bool _isConnected = false;
  bool _isLoading = true;
  String? _error;
  final ScrollController _scrollController = ScrollController();
  StreamSubscription? _stdoutSubscription;
  StreamSubscription? _stderrSubscription;

  @override
  void initState() {
    super.initState();
    _startLogSession();
  }

  @override
  void dispose() {
    _stdoutSubscription?.cancel();
    _stderrSubscription?.cancel();
    _sshService.disconnect();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _startLogSession() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final connected = await _sshService.connect(widget.server);
      if (!connected) {
        throw Exception('No se pudo establecer la conexión SSH');
      }

      await _sshService.startShell();
      
      _isConnected = true;
      _isLoading = false;
      if (mounted) setState(() {});

      // Escuchar salida
      _stdoutSubscription = _sshService.shellOutput.listen((data) {
        _addLogText(data);
      });

      _stderrSubscription = _sshService.shellError.listen((data) {
        _addLogText(data, isError: true);
      });

      // Ejecutar el comando del log
      // Usamos \n para enviarlo al shell
      _sshService.sendInput('${widget.logCommand}\n');

    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString();
        });
      }
    }
  }

  void _addLogText(String text, {bool isError = false}) {
    if (!mounted) return;
    
    // El texto puede contener saltos de línea y códigos ANSI
    // Para simplificar, solo mostramos el texto plano
    // quitando códigos de colores ANSI básicos si es necesario, 
    // pero tail -f suele ser texto limpio
    
    setState(() {
      _logLines.add(text);
      if (_logLines.length > 500) {
        _logLines.removeAt(0);
      }
    });

    // Auto scroll al final
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.logName, style: const TextStyle(fontSize: 16)),
            Text(
              widget.server.name,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
              ),
            ),
          ],
        ),
        actions: [
          if (_isConnected)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                _stdoutSubscription?.cancel();
                _stderrSubscription?.cancel();
                _sshService.disconnect();
                _logLines.clear();
                _startLogSession();
              },
            ),
        ],
      ),
      body: _buildBody(isDark),
      backgroundColor: Colors.black, // Estilo terminal
    );
  }

  Widget _buildBody(bool isDark) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppTheme.primaryColor),
            SizedBox(height: 16),
            Text('Iniciando sesión de log...', style: TextStyle(color: Colors.white)),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 60, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Error: $_error',
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _startLogSession,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(12),
      itemCount: _logLines.length,
      itemBuilder: (context, index) {
        return SelectableText(
          _logLines[index],
          style: const TextStyle(
            color: Color(0xFFE2E8F0),
            fontFamily: 'monospace',
            fontSize: 12,
          ),
        );
      },
    );
  }
}
