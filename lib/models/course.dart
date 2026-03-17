class Course {
  final int? id;
  final String title;
  final String teacher;
  final String colorHex; // ex: "#6A4C93"

  const Course({
    this.id,
    required this.title,
    required this.teacher,
    required this.colorHex,
  });

  Course copyWith({int? id, String? title, String? teacher, String? colorHex}) {
    return Course(
      id: id ?? this.id,
      title: title ?? this.title,
      teacher: teacher ?? this.teacher,
      colorHex: colorHex ?? this.colorHex,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'teacher': teacher,
    'colorHex': colorHex,
  };

  factory Course.fromMap(Map<String, dynamic> map) => Course(
    id: map['id'] as int?,
    title: map['title'] as String,
    teacher: map['teacher'] as String,
    colorHex: map['colorHex'] as String,
  );
}
