class ScheduledTask {
  final int? id;
  final int serverId;
  final String serverName;
  final String command;
  final DateTime executionTime;
  final String status; // pending, running, completed, failed, cancelled
  final String? result;
  final DateTime createdAt;

  ScheduledTask({
    this.id,
    required this.serverId,
    required this.serverName,
    required this.command,
    required this.executionTime,
    this.status = 'pending',
    this.result,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'serverId': serverId,
      'serverName': serverName,
      'command': command,
      'executionTime': executionTime.toIso8601String(),
      'status': status,
      'result': result,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ScheduledTask.fromMap(Map<String, dynamic> map) {
    return ScheduledTask(
      id: map['id'] as int?,
      serverId: map['serverId'] as int,
      serverName: map['serverName'] as String,
      command: map['command'] as String,
      executionTime: DateTime.parse(map['executionTime'] as String),
      status: map['status'] as String,
      result: map['result'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  ScheduledTask copyWith({
    int? id,
    int? serverId,
    String? serverName,
    String? command,
    DateTime? executionTime,
    String? status,
    String? result,
    DateTime? createdAt,
  }) {
    return ScheduledTask(
      id: id ?? this.id,
      serverId: serverId ?? this.serverId,
      serverName: serverName ?? this.serverName,
      command: command ?? this.command,
      executionTime: executionTime ?? this.executionTime,
      status: status ?? this.status,
      result: result ?? this.result,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
