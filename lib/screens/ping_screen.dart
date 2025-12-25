import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/server.dart';
import '../services/ssh_service.dart';
import '../theme/app_theme.dart';
import '../providers/settings_provider.dart';

class PingScreen extends StatefulWidget {
  final Server server;
  const PingScreen({super.key, required this.server});

  @override
  State<PingScreen> createState() => _PingScreenState();
}

class _PingEntry {
  final int seq;
  final int? latency;
  final DateTime timestamp;

  _PingEntry(this.seq, this.latency, this.timestamp);
}

class _PingScreenState extends State<PingScreen> {
  final List<_PingEntry> _results = [];
  bool _isPinging = true;
  Timer? _timer;
  int _seq = 1;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _startPing();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _startPing() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (!_isPinging) return;

      final latency = await SSHService.pingServer(
        widget.server.host,
        widget.server.port,
      );

      if (!mounted) return;

      setState(() {
        _results.insert(0, _PingEntry(_seq++, latency, DateTime.now()));
      });
      
      // Auto-scroll logic if needed, but we are inserting at 0 so new ones are on top
    });
  }

  void _togglePing() {
    setState(() {
      _isPinging = !_isPinging;
    });
  }

  String _maskHost(String host, bool isPrivate) {
    if (!isPrivate || host.isEmpty) return host;
    return host.substring(0, host.length > 3 ? 3 : 1).padRight(host.length, '*');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Ping a ${widget.server.name}'),
        actions: [
          IconButton(
            icon: Icon(_isPinging ? Icons.stop : Icons.play_arrow),
            color: _isPinging ? Colors.red : Colors.green,
            onPressed: _togglePing,
            tooltip: _isPinging ? 'Detener' : 'Reanudar',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HOST: ${_maskHost(widget.server.host, settings.isPrivateMode)}:${widget.server.port}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                ),
                const SizedBox(height: 4),
                Text(
                  _isPinging ? 'Enviando paquetes cada 1s...' : 'Ping detenido',
                  style: TextStyle(
                    fontSize: 12,
                    color: _isPinging ? Colors.green : Colors.orange,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _results.length,
              itemBuilder: (context, index) {
                final result = _results[index];
                final success = result.latency != null;
                final maskedHost = _maskHost(widget.server.host, settings.isPrivateMode);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Text(
                        '#${result.seq.toString().padLeft(3, '0')}',
                        style: const TextStyle(color: Colors.grey, fontFamily: 'monospace'),
                      ),
                      const SizedBox(width: 16),
                      Icon(
                        success ? Icons.check_circle : Icons.error,
                        size: 16,
                        color: success ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          success 
                              ? 'Respuesta desde $maskedHost: tiempo=${result.latency}ms'
                              : 'Tiempo de espera agotado para $maskedHost',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                            color: success ? null : Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
