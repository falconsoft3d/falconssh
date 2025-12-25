import 'dart:convert';
import 'dart:typed_data';
import 'package:dartssh2/dartssh2.dart';
import 'package:flutter/foundation.dart';
import '../models/server.dart';

class SSHService {
  SSHClient? _client;
  SSHSession? _session;
  
  bool get isConnected => _client != null;

  /// Connect to SSH server
  Future<bool> connect(Server server) async {
    try {
      debugPrint('Connecting to ${server.host}:${server.port}...');
      
      final socket = await SSHSocket.connect(
        server.host,
        server.port,
        timeout: const Duration(seconds: 10),
      );

      _client = SSHClient(
        socket,
        username: server.username,
        onPasswordRequest: () => server.password ?? '',
      );

      debugPrint('Connected successfully to ${server.name}');
      return true;
    } catch (e) {
      debugPrint('Connection error: $e');
      return false;
    }
  }

  /// Execute a command on the remote server
  Future<String> executeCommand(String command) async {
    if (_client == null) {
      throw Exception('Not connected to server');
    }

    try {
      final result = await _client!.run(command);
      return utf8.decode(result);
    } catch (e) {
      debugPrint('Command execution error: $e');
      rethrow;
    }
  }

  /// Read file content via SFTP
  Future<String> readFile(String path) async {
    if (_client == null) throw Exception('Not connected to server');

    try {
      final sftp = await _client!.sftp();
      final file = await sftp.open(path);
      final content = await file.readBytes();
      return utf8.decode(content);
    } catch (e) {
      debugPrint('Error reading file $path: $e');
      rethrow;
    }
  }

  /// Write file content via SFTP
  Future<void> writeFile(String path, String content) async {
    if (_client == null) throw Exception('Not connected to server');

    try {
      final sftp = await _client!.sftp();
      final file = await sftp.open(path, mode: SftpFileOpenMode.write | SftpFileOpenMode.create | SftpFileOpenMode.truncate);
      await file.writeBytes(Uint8List.fromList(utf8.encode(content)));
    } catch (e) {
      debugPrint('Error writing file $path: $e');
      rethrow;
    }
  }

  /// Start an interactive shell session
  Future<SSHSession> startShell() async {
    if (_client == null) {
      throw Exception('Not connected to server');
    }

    try {
      _session = await _client!.shell();
      return _session!;
    } catch (e) {
      debugPrint('Shell start error: $e');
      rethrow;
    }
  }

  /// Send input to the shell
  void sendInput(String input) {
    if (_session == null) {
      throw Exception('No active shell session');
    }
    _session!.write(utf8.encode(input));
  }

  /// Listen to shell output
  Stream<String> get shellOutput {
    if (_session == null) {
      throw Exception('No active shell session');
    }
    return _session!.stdout.map((data) => utf8.decode(data));
  }

  /// Listen to shell errors
  Stream<String> get shellError {
    if (_session == null) {
      throw Exception('No active shell session');
    }
    return _session!.stderr.map((data) => utf8.decode(data));
  }

  /// Test connection to server
  static Future<bool> testConnection(Server server) async {
    try {
      final socket = await SSHSocket.connect(
        server.host,
        server.port,
        timeout: const Duration(seconds: 5),
      );

      final client = SSHClient(
        socket,
        username: server.username,
        onPasswordRequest: () => server.password ?? '',
      );

      // Try to execute a simple command
      await client.run('echo "test"');
      client.close();
      
      return true;
    } catch (e) {
      debugPrint('Connection test failed: $e');
      return false;
    }
  }

  /// Ping server (TCP check) and return latency in ms
  static Future<int?> pingServer(String host, int port) async {
    final stopwatch = Stopwatch()..start();
    try {
      final socket = await SSHSocket.connect(
        host,
        port,
        timeout: const Duration(seconds: 5),
      );
      stopwatch.stop();
      socket.close();
      return stopwatch.elapsedMilliseconds;
    } catch (e) {
      return null;
    }
  }

  /// Get server information
  Future<Map<String, String>> getServerInfo() async {
    if (_client == null) {
      throw Exception('Not connected to server');
    }

    try {
      final info = <String, String>{};
      
      // Get hostname
      final hostname = await _client!.run('hostname');
      info['hostname'] = utf8.decode(hostname).trim();
      
      // Get OS info
      final osInfo = await _client!.run('cat /etc/os-release | grep PRETTY_NAME | cut -d \'"\' -f 2');
      info['os'] = utf8.decode(osInfo).trim();
      if (info['os']!.isEmpty) {
        final uname = await _client!.run('uname -sr');
        info['os'] = utf8.decode(uname).trim();
      }

      // Get Architecture
      final arch = await _client!.run('uname -m');
      info['arch'] = utf8.decode(arch).trim();

      // Get CPU Model
      final cpu = await _client!.run('grep -m 1 "model name" /proc/cpuinfo | cut -d ":" -f 2 | xargs');
      info['cpu'] = utf8.decode(cpu).trim();
      if (info['cpu']!.isEmpty) {
        final cpu2 = await _client!.run('uname -p');
        info['cpu'] = utf8.decode(cpu2).trim();
      }

      // Get RAM Info (Used / Total)
      final ram = await _client!.run("free -h | grep Mem | awk '{print \$3 \" / \" \$2}'");
      info['ram'] = utf8.decode(ram).trim();

      // Get Disk Info (Available)
      final disk = await _client!.run("df -h / | tail -1 | awk '{print \$4}'");
      info['disk_avail'] = utf8.decode(disk).trim();
      
      // Full Disk Info for detail
      final diskFull = await _client!.run("df -h / | tail -1 | awk '{print \$2, \"total,\", \$3, \"usado (\" \$5 \" de uso)\"}'");
      info['disk'] = utf8.decode(diskFull).trim();
      
      // Get uptime
      final uptime = await _client!.run('uptime -p');
      info['uptime'] = utf8.decode(uptime).trim();
      
      return info;
    } catch (e) {
      debugPrint('Error getting server info: $e');
      return {};
    }
  }

  /// Disconnect from server
  void disconnect() {
    _session?.close();
    _client?.close();
    _session = null;
    _client = null;
    debugPrint('Disconnected from server');
  }
}
