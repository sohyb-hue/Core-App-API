class StudentModel {
  final int id;
  final String studentNumber;
  final String fullName;
  final String email;
  final String department;
  final int level;
  final double gpa;
  final bool isActive;
  final DateTime createdAt;

  StudentModel({
    required this.id,
    required this.studentNumber,
    required this.fullName,
    required this.email,
    required this.department,
    required this.level,
    required this.gpa,
    required this.isActive,
    required this.createdAt,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      studentNumber: json['studentNumber']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      department: json['department']?.toString() ?? 'IT',
      level: (json['level'] as num?)?.toInt() ?? 4,
      gpa: (json['gpa'] as num?)?.toDouble() ?? 0.0,
      isActive: json['isActive'] as bool? ?? true,
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toCreateJson() => {
        'studentNumber': studentNumber.trim(),
        'fullName': fullName.trim(),
        'email': email.trim(),
        'department': department.trim(),
        'level': level,
        'gpa': gpa,
      };

  Map<String, dynamic> toUpdateJson() => {
        ...toCreateJson(),
        'isActive': isActive,
      };
}
