class Assignment {
  final int? id;
  final int courseId;
  final String title;
  final DateTime dueAt;
  final bool isDone;
  final DateTime createdAt;

  const Assignment({
    this.id,
    required this.courseId,
    required this.title,
    required this.dueAt,
    this.isDone = false,
    required this.createdAt,
  });

  Assignment copyWith({
    int? id,
    int? courseId,
    String? title,
    DateTime? dueAt,
    bool? isDone,
    DateTime? createdAt,
  }) {
    return Assignment(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      title: title ?? this.title,
      dueAt: dueAt ?? this.dueAt,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'courseId': courseId,
    'title': title,
    'dueAt': dueAt.millisecondsSinceEpoch,
    'isDone': isDone ? 1 : 0,
    'createdAt': createdAt.millisecondsSinceEpoch,
  };

  factory Assignment.fromMap(Map<String, dynamic> map) => Assignment(
    id: map['id'] as int?,
    courseId: map['courseId'] as int,
    title: map['title'] as String,
    dueAt: DateTime.fromMillisecondsSinceEpoch(map['dueAt'] as int),
    isDone: (map['isDone'] as int) == 1,
    createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
  );
}
