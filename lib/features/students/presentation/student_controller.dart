import 'package:get/get.dart';
import '../../../core/network/api_error_handler.dart';
import '../../../core/storage/token_storage_service.dart';
import '../data/student_model.dart';
import '../data/student_repository.dart';

class StudentController extends GetxController {
  final StudentRepository _repo;
  final TokenStorageService _storage;

  StudentController(this._repo, this._storage);

  final students = <StudentModel>[].obs;
  final isLoading = false.obs;
  final isSaving = false.obs;
  final errorMessage = ''.obs;
  final searchQuery = ''.obs;

  String get currentUserEmail => _storage.userEmail ?? 'مستخدم مسجل';
  String get currentUserRole => _storage.userRole ?? 'User';

  @override
  void onInit() {
    super.onInit();
    fetchStudents();
  }

  Future<void> fetchStudents() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final list = await _repo.getAll(search: searchQuery.value);
      students.assignAll(list);
    } catch (e) {
      errorMessage.value = ApiErrorHandler.parse(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createStudent(StudentModel student) async {
    isSaving.value = true;
    try {
      await _repo.create(student);
      Get.back();
      await fetchStudents();
      Get.snackbar('نجاح', 'تمت إضافة الطالب إلى الخادم بنجاح');
    } catch (e) {
      Get.snackbar('فشل الإضافة', ApiErrorHandler.parse(e));
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> editStudent(StudentModel student) async {
    isSaving.value = true;
    try {
      await _repo.update(student);
      Get.back();
      await fetchStudents();
      Get.snackbar('نجاح', 'تم تعديل بيانات الطالب #${student.id} بنجاح');
    } catch (e) {
      Get.snackbar('فشل التعديل', ApiErrorHandler.parse(e));
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> removeStudent(int id) async {
    try {
      await _repo.delete(id);
      students.removeWhere((s) => s.id == id);
      Get.snackbar('تم الحذف', 'تم حذف الطالب #$id بنجاح');
    } catch (e) {
      Get.snackbar('فشل الحذف', ApiErrorHandler.parse(e));
    }
  }

  Future<void> logout() async {
    await _storage.clearSession();
    Get.offAllNamed('/login');
  }
}
