import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'auth_controller.dart';

class RegisterScreen extends GetView<AuthController> {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إنشاء حساب جديد')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 24),
            TextField(
              controller: controller.fullNameController,
              decoration: const InputDecoration(
                labelText: 'الاسم الكامل',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller.emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'البريد الإلكتروني',
                prefixIcon: Icon(Icons.email_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            Obx(
              () => TextField(
                controller: controller.passwordController,
                obscureText: controller.obscurePassword.value,
                decoration: InputDecoration(
                  labelText: 'كلمة المرور (6 أحرف على الأقل)',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      controller.obscurePassword.value
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: controller.obscurePassword.toggle,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Obx(
              () => DropdownButtonFormField<String>(
                initialValue: controller.selectedRole.value,
                decoration: const InputDecoration(
                  labelText: 'الصلاحية (Role)',
                  prefixIcon: Icon(Icons.admin_panel_settings_outlined),
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Admin', child: Text('Admin (مشرف)')),
                  DropdownMenuItem(
                    value: 'Student',
                    child: Text('Student (طالب)'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) controller.selectedRole.value = val;
                },
              ),
            ),
            const SizedBox(height: 20),
            Obx(
              () => SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed:
                      controller.isLoading.value ? null : controller.register,
                  child: controller.isLoading.value
                      ? const CircularProgressIndicator()
                      : const Text('إنشاء حساب جديد'),
                ),
              ),
            ),
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('لديك حساب بالفعل؟ تسجيل الدخول'),
            ),
          ],
        ),
      ),
    );
  }
}
