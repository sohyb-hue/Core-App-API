import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../main.dart' show useHiveStorage;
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
            const Text('إدارة الطلاب (Offline-First)'),
            Text(
              '${controller.currentUserEmail} (${controller.currentUserRole}) • ${useHiveStorage ? 'Hive' : 'Drift'}',
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),
        actions: [
          Obx(
            () => IconButton(
              tooltip: 'مزامنة الآن',
              onPressed:
                  controller.isSyncing.value ? null : () => controller.syncNow(),
              icon: controller.isSyncing.value
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync),
            ),
          ),
          IconButton(
            tooltip: 'تسجيل الخروج',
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
          _buildStatsBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'ابحث محلياً أو عبر الشبكة بالاسم أو الرقم...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
              onChanged: (val) {
                controller.searchQuery.value = val;
                controller.fetchStudents();
              },
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.students.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.errorMessage.isNotEmpty &&
                  controller.students.isEmpty) {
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
                          onPressed: controller.loadLocalAndSync,
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (controller.students.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () => controller.syncNow(),
                  child: ListView(
                    children: const [
                      SizedBox(height: 160),
                      Center(child: Text('لا يوجد طلاب حالياً. اضغط + للإضافة')),
                    ],
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: () => controller.syncNow(),
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: controller.students.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (ctx, i) {
                    final s = controller.students[i];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(s.id > 0 ? '${s.id}' : 'ج'),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                s.fullName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            _buildStatusBadge(s.syncStatus),
                          ],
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
                              onPressed: () => _showDualDeleteDialog(s),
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

  Widget _buildStatsBar() {
    return Obx(() {
      final total = controller.students.length;
      final synced = controller.syncedCount.value;
      final pending = controller.pendingCount.value;

      return Container(
        margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.blueGrey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blueGrey.shade100),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _statItem('الإجمالي', '$total', Colors.blueGrey.shade800),
            _statItem('متزامن', '$synced', Colors.green.shade700),
            _statItem('قيد المزامنة', '$pending', Colors.orange.shade800),
          ],
        ),
      );
    });
  }

  Widget _statItem(String label, String value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 11, color: color)),
      ],
    );
  }

  Widget _buildStatusBadge(SyncStatus status) {
    late final Color bg;
    late final Color fg;
    late final String text;

    switch (status) {
      case SyncStatus.synced:
        bg = Colors.green.shade50;
        fg = Colors.green.shade800;
        text = 'متزامن';
        break;
      case SyncStatus.pendingCreate:
        bg = Colors.blue.shade50;
        fg = Colors.blue.shade800;
        text = 'بانتظار الرفع';
        break;
      case SyncStatus.pendingUpdate:
        bg = Colors.amber.shade50;
        fg = Colors.amber.shade900;
        text = 'بانتظار التحديث';
        break;
      case SyncStatus.pendingDelete:
        bg = Colors.red.shade50;
        fg = Colors.red.shade800;
        text = 'بانتظار الحذف';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: fg.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: fg),
      ),
    );
  }

  void _showDualDeleteDialog(StudentModel student) {
    Get.dialog(
      AlertDialog(
        title: const Text('خيارات الحذف'),
        content: Text(
          'كيف تريد حذف الطالب "${student.fullName}"؟\n\n'
          '• إزالة من الهاتف فقط: يحذف النسخة المحلية ويبقيها على الخادم.\n'
          '• حذف نهائي: يحذف من الهاتف والخادم (أو يجدول الحذف عند عودة الاتصال).',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          OutlinedButton(
            onPressed: () {
              Get.back();
              controller.removeLocalOnly(student);
            },
            child: const Text('إزالة من الهاتف فقط'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Get.back();
              controller.deletePermanently(student);
            },
            child: const Text('حذف نهائي'),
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
        title: Text(
          isEdit
              ? 'تعديل الطالب ${existing.id > 0 ? '#${existing.id}' : '(محلي)'}'
              : 'إضافة طالب جديد',
        ),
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
                        localId:
                            existing?.localId ?? StudentModel.generateLocalId(),
                        id: existing?.id ?? 0,
                        studentNumber: numCtrl.text,
                        fullName: nameCtrl.text,
                        email: emailCtrl.text,
                        department: deptCtrl.text,
                        level: int.tryParse(levelCtrl.text) ?? 4,
                        gpa: double.tryParse(gpaCtrl.text) ?? 0.0,
                        isActive: isActive.value,
                        createdAt: existing?.createdAt ?? DateTime.now(),
                        syncStatus: existing?.syncStatus ?? SyncStatus.synced,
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
