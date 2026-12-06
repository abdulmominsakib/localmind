/// One fact the user asked LocalMind to remember across chats.
class UserMemory {
  final String id;
  final String text;
  final DateTime createdAt;

  const UserMemory({
    required this.id,
    required this.text,
    required this.createdAt,
  });

  UserMemory copyWith({String? text}) =>
      UserMemory(id: id, text: text ?? this.text, createdAt: createdAt);

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'createdAt': createdAt.toIso8601String(),
  };

  /// Returns null for entries that are malformed or empty.
  static UserMemory? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final text = json['text'];
    if (id is! String || id.isEmpty || text is! String) return null;
    if (text.trim().isEmpty) return null;
    final createdAt = json['createdAt'];
    return UserMemory(
      id: id,
      text: text,
      createdAt:
          (createdAt is String ? DateTime.tryParse(createdAt) : null) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  static List<UserMemory> listFromJson(Object? value) {
    if (value is! List) return const [];
    return value.map(tryFromJson).whereType<UserMemory>().toList();
  }
}
