class Command {
  final int? id;
  final String name;
  final String content;
  final bool isFavorite;
  final DateTime createdAt;

  Command({
    this.id,
    required this.name,
    required this.content,
    this.isFavorite = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'content': content,
      'isFavorite': isFavorite ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Command.fromMap(Map<String, dynamic> map) {
    return Command(
      id: map['id'],
      name: map['name'],
      content: map['content'],
      isFavorite: (map['isFavorite'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  Command copyWith({
    int? id,
    String? name,
    String? content,
    bool? isFavorite,
    DateTime? createdAt,
  }) {
    return Command(
      id: id ?? this.id,
      name: name ?? this.name,
      content: content ?? this.content,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
