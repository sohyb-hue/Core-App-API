import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/student_model.dart';
import 'student_controller.dart';

class StudentsScreen extends GetView<StudentController> {
  const StudentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('إدارة الطلاب (Students API)'),
            Text(
              '${controller.currentUserEmail} (${controller.currentUserRole})',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.fetchStudents,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: controller.logout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showStudentDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('طالب جديد'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'ابحث بالاسم أو الرقم الأكاديمي أو البريد...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
              onChanged: (val) => controller.searchQuery.value = val,
              onSubmitted: (_) => controller.fetchStudents(),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.errorMessage.isNotEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          controller.errorMessage.value,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: controller.fetchStudents,
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (controller.students.isEmpty) {
                return RefreshIndicator(
                  onRefresh: controller.fetchStudents,
                  child: ListView(
                    children: const [
                      SizedBox(height: 180),
                      Center(child: Text('لا يوجد طلاب حالياً. اضغط + للإضافة')),
                    ],
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: controller.fetchStudents,
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: controller.students.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (ctx, i) {
                    final s = controller.students[i];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(child: Text('${s.id}')),
                        title: Text(
                          s.fullName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${s.studentNumber} • ${s.department} • م${s.level} • GPA: ${s.gpa}\n${s.email}',
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () =>
                                  _showStudentDialog(context, existing: s),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => controller.removeStudent(s.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  void _showStudentDialog(BuildContext context, {StudentModel? existing}) {
    final numCtrl = TextEditingController(text: existing?.studentNumber ?? '');
    final nameCtrl = TextEditingController(text: existing?.fullName ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final deptCtrl = TextEditingController(text: existing?.department ?? 'IT');
    final levelCtrl = TextEditingController(
      text: (existing?.level ?? 4).toString(),
    );
    final gpaCtrl = TextEditingController(
      text: (existing?.gpa ?? 3.5).toString(),
    );
    final isActive = (existing?.isActive ?? true).obs;
    final isEdit = existing != null;

    Get.dialog(
      AlertDialog(
        title: Text(isEdit ? 'تعديل الطالب #${existing.id}' : 'إضافة طالب جديد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: numCtrl,
                decoration: const InputDecoration(
                  labelText: 'الرقم الأكاديمي (StudentNumber)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'الاسم الكامل (FullName)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'البريد الإلكتروني (Email)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: deptCtrl,
                decoration: const InputDecoration(
                  labelText: 'القسم (Department)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: levelCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'المستوى (1-6)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: gpaCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'المعدل (0-4)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              if (isEdit)
                Obx(
                  () => SwitchListTile(
                    title: const Text('نشط'),
                    value: isActive.value,
                    onChanged: (v) => isActive.value = v,
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          Obx(
            () => ElevatedButton(
              onPressed: controller.isSaving.value
                  ? null
                  : () {
                      final model = StudentModel(
                        id: existing?.id ?? 0,
                        studentNumber: numCtrl.text,
                        fullName: nameCtrl.text,
                        email: emailCtrl.text,
                        department: deptCtrl.text,
                        level: int.tryParse(levelCtrl.text) ?? 4,
                        gpa: double.tryParse(gpaCtrl.text) ?? 0.0,
                        isActive: isActive.value,
                        createdAt: existing?.createdAt ?? DateTime.now(),
                      );
                      if (isEdit) {
                        controller.editStudent(model);
                      } else {
                        controller.createStudent(model);
                      }
                    },
              child: controller.isSaving.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isEdit ? 'حفظ التعديل' : 'إضافة'),
            ),
          ),
        ],
      ),
    );
  }
}
