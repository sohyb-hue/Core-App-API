import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_error_handler.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/network_service.dart';
import '../../../core/storage/student_local_source.dart';
import 'student_model.dart';

class SyncResult {
  final int pushed;
  final int pulled;
  final List<String> rollbackErrors;
  final bool reachedServer;

  SyncResult({
    this.pushed = 0,
    this.pulled = 0,
    this.rollbackErrors = const [],
    this.reachedServer = true,
  });
}

class StudentRepository {
  final DioClient _client;
  final StudentLocalSource _local;
  final NetworkService _network;

  StudentRepository(this._client, this._local, this._network);

  bool _isClient4xx(Object error) {
    if (error is DioException) {
      final code = error.response?.statusCode;
      return code != null && code >= 400 && code < 500;
    }
    return false;
  }

  Future<List<StudentModel>> getLocalStudents({
    String? search,
    bool includePendingDelete = false,
  }) async {
    final all = await _local.getAll(includePendingDelete: includePendingDelete);
    if (search == null || search.trim().isEmpty) return all;
    final q = search.trim().toLowerCase();
    return all.where((s) {
      return s.fullName.toLowerCase().contains(q) ||
          s.studentNumber.toLowerCase().contains(q) ||
          s.email.toLowerCase().contains(q) ||
          s.department.toLowerCase().contains(q);
    }).toList();
  }

  Future<List<StudentModel>> getPendingChanges() => _local.getPendingChanges();

  /// حفظ محلياً أولاً (pendingCreate) ثم الرفع للخادم مع Rollback عند 4xx
  Future<bool> create(StudentModel input) async {
    final pending = input.copyWith(
      localId: StudentModel.generateLocalId(),
      id: 0,
      createdAt: DateTime.now().toUtc(),
      syncStatus: SyncStatus.pendingCreate,
    );
    await _local.upsert(pending);

    if (!_network.isOnline.value) return false;

    try {
      final res = await _client.dio.post(
        ApiConstants.students,
        data: pending.toCreateJson(),
      );
      final serverItem = StudentModel.fromJson(
        res.data as Map<String, dynamic>,
      );
      await _local.deleteByLocalId(pending.localId);
      await _local.upsert(serverItem);
      return true;
    } catch (e) {
      if (_isClient4xx(e)) {
        await _local.deleteByLocalId(pending.localId);
        rethrow;
      }
      return false;
    }
  }

  /// حفظ التعديل محلياً أولاً (pendingUpdate) ثم التحديث على الخادم مع Rollback عند 4xx
  Future<bool> update(StudentModel updated) async {
    final previous = await _local.getByLocalId(updated.localId);
    final nextStatus = updated.id == 0
        ? SyncStatus.pendingCreate
        : SyncStatus.pendingUpdate;

    final localUpdated = updated.copyWith(syncStatus: nextStatus);
    await _local.upsert(localUpdated);

    if (!_network.isOnline.value || updated.id == 0) return false;

    try {
      final res = await _client.dio.put(
        '${ApiConstants.students}/${updated.id}',
        data: localUpdated.toUpdateJson(),
      );
      final serverItem = StudentModel.fromJson(
        res.data as Map<String, dynamic>,
      );
      await _local.upsert(serverItem);
      return true;
    } catch (e) {
      if (_isClient4xx(e)) {
        if (previous != null) {
          await _local.upsert(previous);
        }
        rethrow;
      }
      return false;
    }
  }

  /// إزالة من الهاتف فقط دون المساس بالخادم
  Future<void> removeLocalOnly(StudentModel student) async {
    await _local.deleteByLocalId(student.localId);
  }

  /// حذف نهائي (محلياً أولاً بحالة pendingDelete ثم الخادم مع Rollback عند 4xx)
  Future<bool> deletePermanently(StudentModel student) async {
    if (student.id == 0) {
      await _local.deleteByLocalId(student.localId);
      return true;
    }

    final previous = await _local.getByLocalId(student.localId);
    await _local.upsert(student.copyWith(syncStatus: SyncStatus.pendingDelete));

    if (!_network.isOnline.value) return false;

    try {
      await _client.dio.delete('${ApiConstants.students}/${student.id}');
      await _local.deleteByLocalId(student.localId);
      return true;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        await _local.deleteByLocalId(student.localId);
        return true;
      }
      if (_isClient4xx(e)) {
        if (previous != null) {
          await _local.upsert(previous);
        }
        rethrow;
      }
      return false;
    }
  }

  /// المزامنة ثنائية المراحل: 1) Push Pending  2) Pull & Merge
  Future<SyncResult> sync() async {
    if (!_network.isOnline.value) {
      return SyncResult(reachedServer: false);
    }

    int pushed = 0;
    final rollbackErrors = <String>[];

    // المرحلة الأولى: دفع التغييرات المحلية المعلقة (Push Pending)
    final pendingList = await _local.getPendingChanges();
    pendingList.sort((a, b) => a.syncStatus.index.compareTo(b.syncStatus.index));

    for (final item in pendingList) {
      try {
        if (item.syncStatus == SyncStatus.pendingCreate) {
          final res = await _client.dio.post(
            ApiConstants.students,
            data: item.toCreateJson(),
          );
          final serverItem = StudentModel.fromJson(
            res.data as Map<String, dynamic>,
          );
          await _local.deleteByLocalId(item.localId);
          await _local.upsert(serverItem);
          pushed++;
        } else if (item.syncStatus == SyncStatus.pendingUpdate) {
          final res = await _client.dio.put(
            '${ApiConstants.students}/${item.id}',
            data: item.toUpdateJson(),
          );
          final serverItem = StudentModel.fromJson(
            res.data as Map<String, dynamic>,
          );
          await _local.upsert(serverItem);
          pushed++;
        } else if (item.syncStatus == SyncStatus.pendingDelete) {
          await _client.dio.delete('${ApiConstants.students}/${item.id}');
          await _local.deleteByLocalId(item.localId);
          pushed++;
        }
      } on DioException catch (e) {
        final code = e.response?.statusCode;
        if (item.syncStatus == SyncStatus.pendingDelete && code == 404) {
          await _local.deleteByLocalId(item.localId);
          pushed++;
        } else if (_isClient4xx(e)) {
          // Rollback عند أخطاء 4xx
          if (item.syncStatus == SyncStatus.pendingCreate) {
            await _local.deleteByLocalId(item.localId);
          } else if (item.syncStatus == SyncStatus.pendingUpdate) {
            // إزالة التعديل المرفوض لتستعيد مرحلة Pull النسخة الصحيحة من الخادم
            await _local.deleteByLocalId(item.localId);
          } else if (item.syncStatus == SyncStatus.pendingDelete) {
            await _local.upsert(item.copyWith(syncStatus: SyncStatus.synced));
          }
          rollbackErrors.add(ApiErrorHandler.parse(e));
        } else {
          // خطأ اتصال أو 5xx: نوقف الدفع ونحفظ البقية للمحاولة القادمة
          return SyncResult(
            pushed: pushed,
            rollbackErrors: rollbackErrors,
            reachedServer: false,
          );
        }
      }
    }

    // المرحلة الثانية: الجلب والدمج من الخادم (Pull & Merge)
    try {
      final res = await _client.dio.get(
        ApiConstants.students,
        queryParameters: {'page': 1, 'pageSize': 50},
      );
      final map = res.data as Map<String, dynamic>;
      final rawList = (map['data'] as List<dynamic>?) ?? [];
      final serverItems = rawList
          .map((e) => StudentModel.fromJson(e as Map<String, dynamic>))
          .toList();

      final currentLocal = await _local.getAll(includePendingDelete: true);
      final pendingIds = currentLocal
          .where((s) => s.syncStatus != SyncStatus.synced)
          .map((s) => s.localId)
          .toSet();
      final serverIds = serverItems.map((s) => s.localId).toSet();

      // حذف السجلات المتزامنة التي لم تعد موجودة على الخادم
      for (final local in currentLocal) {
        if (local.syncStatus == SyncStatus.synced &&
            !serverIds.contains(local.localId)) {
          await _local.deleteByLocalId(local.localId);
        }
      }

      // دمج سجلات الخادم مع الحفاظ على أي تعديلات محلية معلقة
      final toMerge = serverItems
          .where((s) => !pendingIds.contains(s.localId))
          .toList();
      if (toMerge.isNotEmpty) {
        await _local.upsertAll(toMerge);
      }

      return SyncResult(
        pushed: pushed,
        pulled: serverItems.length,
        rollbackErrors: rollbackErrors,
        reachedServer: true,
      );
    } catch (_) {
      return SyncResult(
        pushed: pushed,
        rollbackErrors: rollbackErrors,
        reachedServer: false,
      );
    }
  }
}
