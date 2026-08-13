class Student {
  final int? id;
  final String studentNumber;
  final String firstName;
  final String middleName;
  final String lastName;
  final String email;
  final String course;
  final int yearLevel;

  const Student({
    this.id,
    required this.studentNumber,
    required this.firstName,
    this.middleName = '',
    required this.lastName,
    required this.email,
    required this.course,
    required this.yearLevel,
  });

  String get fullName => [firstName, middleName, lastName]
      .where((part) => part.trim().isNotEmpty)
      .join(' ');

  factory Student.fromJson(Map<String, dynamic> json) => Student(
        id: json['id'] as int?,
        studentNumber: json['studentNumber'] as String,
        firstName: json['firstName'] as String,
        middleName: (json['middleName'] ?? '') as String,
        lastName: json['lastName'] as String,
        email: json['email'] as String,
        course: json['course'] as String,
        yearLevel: json['yearLevel'] as int,
      );

  Map<String, dynamic> toJson() => {
        'studentNumber': studentNumber,
        'firstName': firstName,
        'middleName': middleName,
        'lastName': lastName,
        'email': email,
        'course': course,
        'yearLevel': yearLevel,
      };
}
