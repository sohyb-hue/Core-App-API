import 'package:drift/drift.dart';
import '../../../features/students/data/student_model.dart';
import '../student_local_source.dart';
import 'app_database.dart';

class DriftStudentLocalSource implements StudentLocalSource {
  final AppDatabase _db;

  DriftStudentLocalSource(this._db);

  @override
  Future<void> init() async {
    // يتهيأ Drift تلقائياً عند أول استعلام
    await _db.customSelect('SELECT 1').get();
  }

  StudentModel _fromRow(StudentsTableData row) {
    return StudentModel(
      localId: row.localId,
      id: row.serverId,
      studentNumber: row.studentNumber,
      fullName: row.fullName,
      email: row.email,
      department: row.department,
      level: row.level,
      gpa: row.gpa,
      isActive: row.isActive,
      createdAt: row.createdAt,
      syncStatus: SyncStatus.fromName(row.syncStatus),
    );
  }

  StudentsTableCompanion _toCompanion(StudentModel s) {
    return StudentsTableCompanion(
      localId: Value(s.localId),
      serverId: Value(s.id),
      studentNumber: Value(s.studentNumber.trim()),
      fullName: Value(s.fullName.trim()),
      email: Value(s.email.trim()),
      department: Value(s.department.trim()),
      level: Value(s.level),
      gpa: Value(s.gpa),
      isActive: Value(s.isActive),
      createdAt: Value(s.createdAt.toUtc()),
      syncStatus: Value(s.syncStatus.name),
    );
  }

  @override
  Future<List<StudentModel>> getAll({bool includePendingDelete = false}) async {
    final query = _db.select(_db.studentsTable)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    if (!includePendingDelete) {
      query.where((t) => t.syncStatus.equals(SyncStatus.pendingDelete.name).not());
    }
    final rows = await query.get();
    return rows.map(_fromRow).toList();
  }

  @override
  Future<List<StudentModel>> getPendingChanges() async {
    final rows = await (_db.select(_db.studentsTable)
          ..where((t) => t.syncStatus.equals(SyncStatus.synced.name).not()))
        .get();
    return rows.map(_fromRow).toList();
  }

  @override
  Future<StudentModel?> getByLocalId(String localId) async {
    final row = await (_db.select(_db.studentsTable)
          ..where((t) => t.localId.equals(localId)))
        .getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  @override
  Future<void> upsert(StudentModel student) async {
    await _db
        .into(_db.studentsTable)
        .insertOnConflictUpdate(_toCompanion(student));
  }

  @override
  Future<void> upsertAll(List<StudentModel> students) async {
    await _db.batch((batch) {
      batch.insertAllOnConflictUpdate(
        _db.studentsTable,
        students.map(_toCompanion).toList(),
      );
    });
  }

  @override
  Future<void> deleteByLocalId(String localId) async {
    await (_db.delete(_db.studentsTable)
          ..where((t) => t.localId.equals(localId)))
        .go();
  }

  @override
  Future<void> clearAll() async {
    await _db.delete(_db.studentsTable).go();
  }
}
