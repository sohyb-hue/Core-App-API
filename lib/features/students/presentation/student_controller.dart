import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/network/api_error_handler.dart';
import '../../../core/network/network_service.dart';
import '../../../core/storage/student_local_source.dart';
import '../../../core/storage/token_storage_service.dart';
import '../data/student_model.dart';
import '../data/student_repository.dart';

class StudentController extends GetxController {
  final StudentRepository _repo;
  final TokenStorageService _storage;
  final NetworkService _network;
  final StudentLocalSource _local;

  StudentController(this._repo, this._storage, this._network, this._local);

  final students = <StudentModel>[].obs;
  final isLoading = false.obs;
  final isSaving = false.obs;
  final isSyncing = false.obs;
  final errorMessage = ''.obs;
  final searchQuery = ''.obs;
  final pendingCount = 0.obs;
  final syncedCount = 0.obs;

  String get currentUserEmail => _storage.userEmail ?? 'مستخدم مسجل';
  String get currentUserRole => _storage.userRole ?? 'User';
  bool get isOnline => _network.isOnline.value;

  @override
  void onInit() {
    super.onInit();
    loadLocalAndSync();

    // مزامنة تلقائية فور عودة الاتصال بالإنترنت
    ever<bool>(_network.isOnline, (online) {
      if (online) {
        syncNow(silent: true);
      }
    });
  }

  Future<void> _refreshLocalList() async {
    final list = await _repo.getLocalStudents(search: searchQuery.value);
    students.assignAll(list);
    final allPending = await _repo.getPendingChanges();
    pendingCount.value = allPending.length;
    final allActive = await _repo.getLocalStudents();
    syncedCount.value = allActive
        .where((s) => s.syncStatus == SyncStatus.synced)
        .length;
  }

  Future<void> loadLocalAndSync() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      await _refreshLocalList();
      if (_network.isOnline.value) {
        await syncNow(silent: true);
      }
    } catch (e) {
      errorMessage.value = ApiErrorHandler.parse(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchStudents() async {
    await _refreshLocalList();
    if (_network.isOnline.value) {
      await syncNow(silent: true);
    }
  }

  Future<void> syncNow({bool silent = false}) async {
    if (isSyncing.value) return;
    if (!_network.isOnline.value) {
      if (!silent) {
        Get.snackbar('وضع عدم الاتصال', 'سيتم المزامنة تلقائياً عند عودة الشبكة');
      }
      return;
    }

    isSyncing.value = true;
    try {
      final result = await _repo.sync();
      await _refreshLocalList();

      if (result.rollbackErrors.isNotEmpty) {
        Get.snackbar(
          'تم التراجع (Rollback) عن بعض التغييرات',
          result.rollbackErrors.join('\n'),
          backgroundColor: Colors.orange.shade50,
          colorText: Colors.orange.shade900,
          duration: const Duration(seconds: 5),
        );
      } else if (!silent && result.reachedServer) {
        Get.snackbar(
          'اكتملت المزامنة',
          'تم رفع ${result.pushed} وجلب ${result.pulled} سجل من الخادم',
          backgroundColor: Colors.green.shade50,
          colorText: Colors.green.shade900,
        );
      }
    } finally {
      isSyncing.value = false;
    }
  }

  Future<void> createStudent(StudentModel student) async {
    isSaving.value = true;
    try {
      final syncedImmediately = await _repo.create(student);
      Get.back();
      await _refreshLocalList();
      Get.snackbar(
        syncedImmediately ? 'نجاح' : 'تم الحفظ محلياً (Offline)',
        syncedImmediately
            ? 'تمت إضافة الطالب إلى الخادم بنجاح'
            : 'تم حفظ الطالب محلياً وسيُرفع تلقائياً عند عودة الإنترنت',
      );
    } catch (e) {
      await _refreshLocalList();
      Get.snackbar(
        'فشل الإضافة (تم التراجع)',
        ApiErrorHandler.parse(e),
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> editStudent(StudentModel student) async {
    isSaving.value = true;
    try {
      final syncedImmediately = await _repo.update(student);
      Get.back();
      await _refreshLocalList();
      Get.snackbar(
        syncedImmediately ? 'نجاح' : 'تم التحديث محلياً (Offline)',
        syncedImmediately
            ? 'تم تعديل بيانات الطالب بنجاح'
            : 'تم حفظ التعديل محلياً وسيُرفع تلقائياً عند عودة الإنترنت',
      );
    } catch (e) {
      await _refreshLocalList();
      Get.snackbar(
        'فشل التعديل (تم التراجع)',
        ApiErrorHandler.parse(e),
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> removeLocalOnly(StudentModel student) async {
    await _repo.removeLocalOnly(student);
    await _refreshLocalList();
    Get.snackbar('تمت الإزالة من الهاتف', 'أُزيل السجل من التخزين المحلي فقط');
  }

  Future<void> deletePermanently(StudentModel student) async {
    try {
      final deletedOnServer = await _repo.deletePermanently(student);
      await _refreshLocalList();
      Get.snackbar(
        deletedOnServer ? 'تم الحذف النهائي' : 'بانتظار الحذف (Offline)',
        deletedOnServer
            ? 'تم حذف الطالب نهائياً من الهاتف والخادم'
            : 'أُضيف لجدول الحذف المعلق وسيُحذف من الخادم عند عودة الاتصال',
      );
    } catch (e) {
      await _refreshLocalList();
      Get.snackbar(
        'فشل الحذف (تم التراجع)',
        ApiErrorHandler.parse(e),
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
      );
    }
  }

  Future<void> logout() async {
    await _local.clearAll();
    await _storage.clearSession();
    Get.offAllNamed('/login');
  }
}
