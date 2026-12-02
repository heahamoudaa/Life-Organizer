class OrganizerItem {
  const OrganizerItem({
    required this.id,
    required this.text,
    required this.category,
    required this.createdAt,
    this.dueAt,
    this.isDone = false,
  });

  final String id;
  final String text;
  final String category;
  final DateTime createdAt;
  final DateTime? dueAt;
  final bool isDone;

  Map<String, Object?> toMap() => {
    'id': id, 'text': text, 'category': category,
    'created_at': createdAt.toIso8601String(),
    'due_at': dueAt?.toIso8601String(), 'is_done': isDone ? 1 : 0,
  };

  factory OrganizerItem.fromMap(Map<String, Object?> map) => OrganizerItem(
    id: map['id']! as String,
    text: map['text']! as String,
    category: map['category']! as String,
    createdAt: DateTime.parse(map['created_at']! as String),
    dueAt: map['due_at'] == null ? null : DateTime.parse(map['due_at']! as String),
    isDone: (map['is_done'] as int? ?? 0) == 1,
  );
}
