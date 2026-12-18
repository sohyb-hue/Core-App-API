import '../../features/students/data/student_model.dart';

/// واجهة مجردة للتخزين المحلي المزدوج (Drift SQLite / Hive NoSQL)
abstract class StudentLocalSource {
  Future<void> init();

  Future<List<StudentModel>> getAll({bool includePendingDelete = false});

  Future<List<StudentModel>> getPendingChanges();

  Future<StudentModel?> getByLocalId(String localId);

  Future<void> upsert(StudentModel student);

  Future<void> upsertAll(List<StudentModel> students);

  Future<void> deleteByLocalId(String localId);

  Future<void> clearAll();
}
