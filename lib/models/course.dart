class Course {
  final String id;
  final String name;
  final String colorHex;
  final String? instructor;
  final DateTime createdAt;

  const Course({
    required this.id,
    required this.name,
    required this.colorHex,
    this.instructor,
    required this.createdAt,
  });

  Course copyWith({
    String? name,
    String? colorHex,
    String? instructor,
  }) =>
      Course(
        id: id,
        name: name ?? this.name,
        colorHex: colorHex ?? this.colorHex,
        instructor: instructor ?? this.instructor,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'colorHex': colorHex,
        'instructor': instructor,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Course.fromJson(Map<String, dynamic> json) => Course(
        id: json['id'] as String,
        name: json['name'] as String,
        colorHex: json['colorHex'] as String? ?? '#E3F2FD',
        instructor: json['instructor'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
