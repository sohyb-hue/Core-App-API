import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/network/dio_client.dart';
import 'core/network/network_service.dart';
import 'core/storage/drift/app_database.dart';
import 'core/storage/drift/drift_student_local_source.dart';
import 'core/storage/hive/hive_student_local_source.dart';
import 'core/storage/student_local_source.dart';
import 'core/storage/token_storage_service.dart';
import 'core/widgets/global_connection_banner.dart';
import 'routes/app_pages.dart';

// مفتاح التبديل بسطر واحد بين Drift (false) و Hive (true)
const bool useHiveStorage = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1) تهيئة خزنة التوكن بـ GetStorage
  final storage = await Get.putAsync<TokenStorageService>(
    () => TokenStorageService().init(),
    permanent: true,
  );

  // 2) تهيئة محرك التخزين المحلي المختار (Drift SQLite أو Hive NoSQL)
  await Get.putAsync<StudentLocalSource>(
    () async {
      final StudentLocalSource local = useHiveStorage
          ? HiveStudentLocalSource()
          : DriftStudentLocalSource(AppDatabase());
      await local.init();
      return local;
    },
    permanent: true,
  );

  // 3) تهيئة مراقبة الشبكة الحقيقية
  await Get.putAsync<NetworkService>(
    () => NetworkService().init(),
    permanent: true,
  );

  // 4) تهيئة عميل Dio المركزي وحقن AuthInterceptor
  Get.put<DioClient>(DioClient(storage), permanent: true);

  runApp(const UmsOfflineFirstApp());
}

class UmsOfflineFirstApp extends StatelessWidget {
  const UmsOfflineFirstApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'UMS Students Offline-First',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'YE'),
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF02569B),
        useMaterial3: true,
      ),
      builder: (context, child) {
        return Column(
          children: [
            const GlobalConnectionBanner(),
            Expanded(child: child ?? const SizedBox.shrink()),
          ],
        );
      },
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
    );
  }
}
