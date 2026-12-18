import 'package:get/get.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/students/data/student_repository.dart';
import '../features/students/presentation/student_controller.dart';
import '../features/students/presentation/students_screen.dart';
import 'auth_guard_middleware.dart';

class AppPages {
  static const initial = '/students';

  static final routes = <GetPage>[
    GetPage(
      name: '/login',
      page: () => const LoginScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AuthRepository(Get.find(), Get.find()));
        Get.lazyPut(() => AuthController(Get.find()));
      }),
    ),
    GetPage(
      name: '/register',
      page: () => const RegisterScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AuthRepository(Get.find(), Get.find()));
        Get.lazyPut(() => AuthController(Get.find()));
      }),
    ),
    GetPage(
      name: '/students',
      page: () => const StudentsScreen(),
      middlewares: [AuthGuardMiddleware()],
      binding: BindingsBuilder(() {
        Get.lazyPut(
          () => StudentRepository(Get.find(), Get.find(), Get.find()),
        );
        Get.lazyPut(
          () => StudentController(
            Get.find(),
            Get.find(),
            Get.find(),
            Get.find(),
          ),
        );
      }),
    ),
  ];
}
