import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/network/dio_client.dart';
import 'core/storage/token_storage_service.dart';
import 'routes/app_pages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1) تهيئة خزنة التوكن بـ GetStorage قبل إقلاع الواجهة
  final storage = await Get.putAsync<TokenStorageService>(
    () => TokenStorageService().init(),
    permanent: true,
  );

  // 2) تهيئة عميل Dio المركزي وحقن المعترض AuthInterceptor
  Get.put<DioClient>(DioClient(storage), permanent: true);

  runApp(const UmsCategoriesApiApp());
}

class UmsCategoriesApiApp extends StatelessWidget {
  const UmsCategoriesApiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'UMS Categories REST API',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'YE'),
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF02569B),
        useMaterial3: true,
      ),
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
    );
  }
}
