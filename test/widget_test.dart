import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ums_api_categories_app/core/storage/drift/app_database.dart';
import 'package:ums_api_categories_app/core/storage/drift/drift_student_local_source.dart';
import 'package:ums_api_categories_app/core/storage/hive/hive_student_local_source.dart';
import 'package:ums_api_categories_app/features/students/data/student_model.dart';

void main() {
  test('StudentModel parses JSON, local map, and SyncStatus', () {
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

    expect(model.localId, 'srv_2');
    expect(model.syncStatus, SyncStatus.synced);

    final pending = model.copyWith(syncStatus: SyncStatus.pendingUpdate);
    final restored = StudentModel.fromLocalMap(pending.toLocalMap());
    expect(restored.syncStatus, SyncStatus.pendingUpdate);
    expect(restored.gpa, 3.92);
  });

  test('HiveStudentLocalSource CRUD and pending filtering', () async {
    final dir = await Directory.systemTemp.createTemp('hive_student_test_');
    final hiveSource = HiveStudentLocalSource(customPath: dir.path);
    try {
      await hiveSource.init();

      final s1 = StudentModel(
        localId: 'loc_1',
        id: 0,
        studentNumber: '202601',
        fullName: 'طالب تجريبي',
        email: 't1@ums.edu.ye',
        department: 'IT',
        level: 4,
        gpa: 3.5,
        isActive: true,
        createdAt: DateTime.utc(2026, 12, 1),
        syncStatus: SyncStatus.pendingCreate,
      );
      final s2 = s1.copyWith(
        localId: 'srv_5',
        id: 5,
        syncStatus: SyncStatus.pendingDelete,
      );

      await hiveSource.upsertAll([s1, s2]);

      final visible = await hiveSource.getAll();
      expect(visible.length, 1);
      expect(visible.first.localId, 'loc_1');

      final pending = await hiveSource.getPendingChanges();
      expect(pending.length, 2);

      await hiveSource.deleteByLocalId('loc_1');
      expect((await hiveSource.getAll(includePendingDelete: true)).length, 1);
    } finally {
      await hiveSource.close();
      await dir.delete(recursive: true);
    }
  });

  test('DriftStudentLocalSource CRUD and pending filtering', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final driftSource = DriftStudentLocalSource(db);
    await driftSource.init();

    final s1 = StudentModel(
      localId: 'loc_10',
      id: 0,
      studentNumber: '202610',
      fullName: 'طالب درفت',
      email: 'd1@ums.edu.ye',
      department: 'CS',
      level: 3,
      gpa: 3.8,
      isActive: true,
      createdAt: DateTime.utc(2026, 12, 2),
      syncStatus: SyncStatus.pendingCreate,
    );
    final s2 = s1.copyWith(
      localId: 'srv_9',
      id: 9,
      syncStatus: SyncStatus.pendingDelete,
    );

    await driftSource.upsertAll([s1, s2]);

    final visible = await driftSource.getAll();
    expect(visible.length, 1);
    expect(visible.first.localId, 'loc_10');

    final pending = await driftSource.getPendingChanges();
    expect(pending.length, 2);

    await driftSource.deleteByLocalId('loc_10');
    expect((await driftSource.getAll(includePendingDelete: true)).length, 1);

    await db.close();
  });
}
