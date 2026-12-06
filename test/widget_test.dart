import 'package:flutter_test/flutter_test.dart';
import 'package:ums_api_categories_app/features/students/data/student_model.dart';

void main() {
  test('StudentModel parses JSON and serializes for create/update', () {
    final model = StudentModel.fromJson({
      'id': 2,
      'studentNumber': '2023110002',
      'fullName': 'صهيب محمد قائد',
      'email': 'sohyb@ums.edu.ye',
      'department': 'OS',
      'level': 4,
      'gpa': 3.92,
      'isActive': true,
      'createdAt': '2026-11-28T22:30:02.5569595',
    });

    expect(model.id, 2);
    expect(model.studentNumber, '2023110002');
    expect(model.gpa, 3.92);
    expect(model.toCreateJson()['department'], 'OS');
    expect(model.toUpdateJson()['isActive'], true);
  });
}
