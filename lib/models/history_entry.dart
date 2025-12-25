class HistoryEntry {
  final int? id;
  final int serverId;
  final String serverName;
  final DateTime timestamp;

  HistoryEntry({
    this.id,
    required this.serverId,
    required this.serverName,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'serverId': serverId,
      'serverName': serverName,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory HistoryEntry.fromMap(Map<String, dynamic> map) {
    return HistoryEntry(
      id: map['id'] as int?,
      serverId: map['serverId'] as int,
      serverName: map['serverName'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }
}
