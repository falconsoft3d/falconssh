import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/server.dart';
import '../services/ssh_service.dart';
import '../theme/app_theme.dart';

class ServerMonitoringScreen extends StatefulWidget {
  final Server server;

  const ServerMonitoringScreen({super.key, required this.server});

  @override
  State<ServerMonitoringScreen> createState() => _ServerMonitoringScreenState();
}

class _ServerMonitoringScreenState extends State<ServerMonitoringScreen> {
  final List<FlSpot> _ramData = [];
  final List<FlSpot> _cpuData = [];
  final List<DateTime> _timestamps = [];
  Timer? _updateTimer;
  bool _isLoading = true;
  String? _errorMessage;
  int _dataPoints = 0;
  final int _maxDataPoints = 30;
  
  double _currentRam = 0;
  double _currentCpu = 0;
  String _ramUsage = '';
  String _cpuInfo = '';

  @override
  void initState() {
    super.initState();
    _startMonitoring();
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  void _startMonitoring() {
    _fetchMetrics();
    _updateTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      _fetchMetrics();
    });
  }

  Future<void> _fetchMetrics() async {
    final ssh = SSHService();
    
    try {
      final success = await ssh.connect(widget.server);
      if (success) {
        // Obtener uso de RAM (porcentaje)
        final ramPercent = await ssh.executeCommand(
          "free | grep Mem | awk '{print (\$3/\$2) * 100.0}'",
        );
        
        // Obtener uso de CPU (porcentaje)
        final cpuPercent = await ssh.executeCommand(
          "top -bn1 | grep 'Cpu(s)' | sed 's/.*, *\\([0-9.]*\\)%* id.*/\\1/' | awk '{print 100 - \$1}'",
        );
        
        // Obtener información detallada de RAM
        final ramInfo = await ssh.executeCommand(
          "free -h | grep Mem | awk '{print \$3 \" / \" \$2}'",
        );
        
        // Obtener información de CPU
        final cpuInfo = await ssh.executeCommand(
          "grep -m 1 'model name' /proc/cpuinfo | cut -d ':' -f 2 | xargs",
        );

        if (mounted) {
          setState(() {
            final ram = double.tryParse(ramPercent.trim()) ?? 0;
            final cpu = double.tryParse(cpuPercent.trim()) ?? 0;
            
            _currentRam = ram;
            _currentCpu = cpu;
            _ramUsage = ramInfo.trim();
            _cpuInfo = cpuInfo.trim();
            
            _ramData.add(FlSpot(_dataPoints.toDouble(), ram));
            _cpuData.add(FlSpot(_dataPoints.toDouble(), cpu));
            _timestamps.add(DateTime.now());
            
            if (_ramData.length > _maxDataPoints) {
              _ramData.removeAt(0);
              _cpuData.removeAt(0);
              _timestamps.removeAt(0);
              // Reajustar índices
              for (int i = 0; i < _ramData.length; i++) {
                _ramData[i] = FlSpot(i.toDouble(), _ramData[i].y);
                _cpuData[i] = FlSpot(i.toDouble(), _cpuData[i].y);
              }
              _dataPoints = _maxDataPoints - 1;
            }
            
            _dataPoints++;
            _isLoading = false;
            _errorMessage = null;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMessage = 'Error al conectar con el servidor';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error: ${e.toString()}';
          _isLoading = false;
        });
      }
    } finally {
      ssh.disconnect();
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
            const Text('Monitoreo en Tiempo Real', style: TextStyle(fontSize: 18)),
            Text(
              widget.server.name,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _ramData.clear();
                _cpuData.clear();
                _timestamps.clear();
                _dataPoints = 0;
                _isLoading = true;
              });
              _fetchMetrics();
            },
          ),
        ],
      ),
      body: _isLoading && _ramData.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null && _ramData.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(_errorMessage!),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _isLoading = true;
                            _errorMessage = null;
                          });
                          _fetchMetrics();
                        },
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // RAM Chart
                      _buildMetricCard(
                        isDark: isDark,
                        title: 'Uso de RAM',
                        icon: Icons.memory,
                        color: const Color(0xFF3B82F6),
                        currentValue: _currentRam,
                        info: _ramUsage,
                        data: _ramData,
                        timestamps: _timestamps,
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // CPU Chart
                      _buildMetricCard(
                        isDark: isDark,
                        title: 'Uso de CPU',
                        icon: Icons.speed,
                        color: const Color(0xFF10B981),
                        currentValue: _currentCpu,
                        info: _cpuInfo,
                        data: _cpuData,
                        timestamps: _timestamps,
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Info card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E293B) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: AppTheme.primaryColor,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Los datos se actualizan cada 2 segundos. Mostrando los últimos $_maxDataPoints registros.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? Colors.white70 : Colors.black54,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildMetricCard({
    required bool isDark,
    required String title,
    required IconData icon,
    required Color color,
    required double currentValue,
    required String info,
    required List<FlSpot> data,
    required List<DateTime> timestamps,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    if (info.isNotEmpty)
                      Text(
                        info,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white60 : Colors.black54,
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${currentValue.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Chart
          if (data.isNotEmpty)
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 25,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: isDark
                            ? Colors.white.withOpacity(0.05)
                            : Colors.black.withOpacity(0.05),
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: data.length > 10 ? (data.length / 5).ceilToDouble() : 1,
                        reservedSize: 32,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < timestamps.length) {
                            final time = timestamps[index];
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                DateFormat('HH:mm:ss').format(time),
                                style: TextStyle(
                                  color: isDark ? Colors.white60 : Colors.black54,
                                  fontSize: 9,
                                ),
                              ),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 25,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '${value.toInt()}%',
                            style: TextStyle(
                              color: isDark ? Colors.white60 : Colors.black54,
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: data.length > 1 ? data.length.toDouble() - 1 : 1,
                  minY: 0,
                  maxY: 100,
                  lineBarsData: [
                    LineChartBarData(
                      spots: data,
                      isCurved: true,
                      color: color,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: color.withOpacity(0.1),
                      ),
                    ),
                  ],
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (touchedSpot) => 
                          isDark ? const Color(0xFF334155) : Colors.white,
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          return LineTooltipItem(
                            '${spot.y.toStringAsFixed(1)}%',
                            TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ),
                ),
              ),
            )
          else
            const SizedBox(
              height: 200,
              child: Center(child: Text('Recopilando datos...')),
            ),
        ],
      ),
    );
  }
}
