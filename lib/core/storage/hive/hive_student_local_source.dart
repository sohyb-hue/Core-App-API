import 'package:hive_flutter/hive_flutter.dart';
import '../../../features/students/data/student_model.dart';
import '../student_local_source.dart';

class HiveStudentLocalSource implements StudentLocalSource {
  static const String _boxName = 'ums_students_hive_box';
  late Box<Map> _box;
  final String? customPath;

  HiveStudentLocalSource({this.customPath});

  @override
  Future<void> init() async {
    if (customPath != null) {
      Hive.init(customPath);
    } else {
      await Hive.initFlutter();
    }
    _box = await Hive.openBox<Map>(_boxName);
  }

  Future<void> close() async {
    if (_box.isOpen) {
      await _box.close();
    }
  }

  @override
  Future<List<StudentModel>> getAll({bool includePendingDelete = false}) async {
    final list = _box.values
        .map((m) => StudentModel.fromLocalMap(m))
        .where((s) =>
            includePendingDelete || s.syncStatus != SyncStatus.pendingDelete)
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<List<StudentModel>> getPendingChanges() async {
    return _box.values
        .map((m) => StudentModel.fromLocalMap(m))
        .where((s) => s.syncStatus != SyncStatus.synced)
        .toList();
  }

  @override
  Future<StudentModel?> getByLocalId(String localId) async {
    final map = _box.get(localId);
    return map == null ? null : StudentModel.fromLocalMap(map);
  }

  @override
  Future<void> upsert(StudentModel student) async {
    await _box.put(student.localId, student.toLocalMap());
  }

  @override
  Future<void> upsertAll(List<StudentModel> students) async {
    final entries = {for (final s in students) s.localId: s.toLocalMap()};
    await _box.putAll(entries);
  }

  @override
  Future<void> deleteByLocalId(String localId) async {
    await _box.delete(localId);
  }

  @override
  Future<void> clearAll() async {
    await _box.clear();
  }
}
