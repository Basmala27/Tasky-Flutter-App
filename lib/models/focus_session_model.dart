class FocusSession {
  final int? id;
  final String name;
  final int durationSeconds;
  final DateTime createdAt;

  FocusSession({
    this.id,
    required this.name,
    required this.durationSeconds,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'durationSeconds': durationSeconds,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory FocusSession.fromMap(Map<String, dynamic> map) {
    return FocusSession(
      id: map['id'],
      name: map['name'],
      durationSeconds: map['durationSeconds'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
