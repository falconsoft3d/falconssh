import 'dart:convert';

class Server {
  final int? id;
  final String name;
  final String host;
  final int port;
  final String username;
  final String? password;
  final String? privateKey;
  final bool isFavorite;
  final String iconType;
  final String iconColor;
  final bool isOnline;
  final String? description;
  final String? logsJson;
  final String? category;
  final String? diskInfo;
  final String? ramInfo;
  final String? diskAvailable;
  final String? editableFilesJson;
  final DateTime createdAt;
  final DateTime updatedAt;

  Server({
    this.id,
    required this.name,
    required this.host,
    this.port = 22,
    required this.username,
    this.password,
    this.privateKey,
    this.isFavorite = false,
    this.iconType = 'dns',
    this.iconColor = 'blue',
    this.isOnline = false,
    this.description,
    this.logsJson,
    this.category,
    this.diskInfo,
    this.ramInfo,
    this.diskAvailable,
    this.editableFilesJson,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  List<Map<String, String>> get logs {
    if (logsJson == null || logsJson!.isEmpty) return [];
    try {
      final List<dynamic> decoded = jsonDecode(logsJson!);
      return decoded.map((e) => Map<String, String>.from(e)).toList();
    } catch (e) {
      return [];
    }
  }

  List<Map<String, String>> get editableFiles {
    if (editableFilesJson == null || editableFilesJson!.isEmpty) return [];
    try {
      final List<dynamic> decoded = jsonDecode(editableFilesJson!);
      return decoded.map((e) => Map<String, String>.from(e)).toList();
    } catch (e) {
      return [];
    }
  }

  // Convert Server to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'host': host,
      'port': port,
      'username': username,
      'password': password,
      'privateKey': privateKey,
      'isFavorite': isFavorite ? 1 : 0,
      'iconType': iconType,
      'iconColor': iconColor,
      'isOnline': isOnline ? 1 : 0,
      'description': description,
      'logsJson': logsJson,
      'category': category,
      'diskInfo': diskInfo,
      'ramInfo': ramInfo,
      'diskAvailable': diskAvailable,
      'editableFilesJson': editableFilesJson,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create Server from Map
  factory Server.fromMap(Map<String, dynamic> map) {
    return Server(
      id: map['id'] as int?,
      name: map['name'] as String,
      host: map['host'] as String,
      port: map['port'] as int,
      username: map['username'] as String,
      password: map['password'] as String?,
      privateKey: map['privateKey'] as String?,
      isFavorite: (map['isFavorite'] as int? ?? 0) == 1,
      iconType: map['iconType'] as String,
      iconColor: map['iconColor'] as String,
      isOnline: (map['isOnline'] as int? ?? 0) == 1,
      description: map['description'] as String?,
      logsJson: map['logsJson'] as String?,
      category: map['category'] as String?,
      diskInfo: map['diskInfo'] as String?,
      ramInfo: map['ramInfo'] as String?,
      diskAvailable: map['diskAvailable'] as String?,
      editableFilesJson: map['editableFilesJson'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  // Copy with method for updates
  Server copyWith({
    int? id,
    String? name,
    String? host,
    int? port,
    String? username,
    String? password,
    String? privateKey,
    bool? isFavorite,
    String? iconType,
    String? iconColor,
    bool? isOnline,
    String? description,
    String? logsJson,
    String? category,
    String? diskInfo,
    String? ramInfo,
    String? diskAvailable,
    String? editableFilesJson,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Server(
      id: id ?? this.id,
      name: name ?? this.name,
      host: host ?? this.host,
      port: port ?? this.port,
      username: username ?? this.username,
      password: password ?? this.password,
      privateKey: privateKey ?? this.privateKey,
      isFavorite: isFavorite ?? this.isFavorite,
      iconType: iconType ?? this.iconType,
      iconColor: iconColor ?? this.iconColor,
      isOnline: isOnline ?? this.isOnline,
      description: description ?? this.description,
      logsJson: logsJson ?? this.logsJson,
      category: category ?? this.category,
      diskInfo: diskInfo ?? this.diskInfo,
      ramInfo: ramInfo ?? this.ramInfo,
      diskAvailable: diskAvailable ?? this.diskAvailable,
      editableFilesJson: editableFilesJson ?? this.editableFilesJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
