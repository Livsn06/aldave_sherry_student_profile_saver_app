import 'dart:convert';

class StudentProfile {
  final String name;
  final int age;
  final double gradeAverage;
  final bool isEnrolled;

  StudentProfile({
    required this.name,
    required this.age,
    required this.gradeAverage,
    required this.isEnrolled,
  });

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      name: json['name'] as String? ?? '',
      age: json['age'] as int? ?? 0,
      gradeAverage: (json['gradeAverage'] as num?)?.toDouble() ?? 0.0,
      isEnrolled: json['isEnrolled'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'age': age,
      'gradeAverage': gradeAverage,
      'isEnrolled': isEnrolled,
    };
  }

  String toJsonString() => jsonEncode(toJson());

  static StudentProfile fromJsonString(String jsonString) {
    final map = jsonDecode(jsonString) as Map<String, dynamic>;
    return StudentProfile.fromJson(map);
  }
}
