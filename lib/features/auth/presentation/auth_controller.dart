import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/network/api_error_handler.dart';
import '../data/auth_repository.dart';

class AuthController extends GetxController {
  final AuthRepository _repo;
  AuthController(this._repo);

  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final selectedRole = 'Admin'.obs;
  final isLoading = false.obs;
  final obscurePassword = true.obs;

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (!GetUtils.isEmail(email) || password.isEmpty) {
      Get.snackbar('تنبيه', 'يرجى إدخال بريد إلكتروني صحيح وكلمة المرور');
      return;
    }

    isLoading.value = true;
    try {
      await _repo.login(email, password);
      Get.offAllNamed('/students');
    } catch (e) {
      Get.snackbar(
        'فشل تسجيل الدخول',
        ApiErrorHandler.parse(e),
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register() async {
    final fullName = fullNameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (fullName.length < 3) {
      Get.snackbar('تنبيه', 'الاسم الكامل يجب ألا يقل عن 3 أحرف');
      return;
    }
    if (!GetUtils.isEmail(email) || password.length < 6) {
      Get.snackbar('تنبيه', 'أدخل بريداً صحيحاً وكلمة مرور من 6 أحرف على الأقل');
      return;
    }

    isLoading.value = true;
    try {
      await _repo.register(
        fullName: fullName,
        email: email,
        password: password,
        role: selectedRole.value,
      );
      Get.snackbar(
        'تم بنجاح',
        'تم إنشاء الحساب وتسجيل الدخول بنجاح!',
        backgroundColor: Colors.green.shade50,
        colorText: Colors.green.shade900,
      );
      Get.offAllNamed('/students');
    } catch (e) {
      Get.snackbar(
        'فشل إنشاء الحساب',
        ApiErrorHandler.parse(e),
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
