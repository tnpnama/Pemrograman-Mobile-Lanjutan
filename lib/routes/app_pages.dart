import 'package:get/get.dart';
import '../pages/login_page.dart';
import '../pages/register_page.dart';
import '../pages/home_page.dart';
import '../controllers/login_controller.dart';

class AppPages {
  static const initial = '/login';

  static final routes = [
    GetPage(
      name: '/login',
      page: () => const LoginPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<LoginController>(() => LoginController());
      }),
    ),
    GetPage(
      name: '/register',
      page: () => const RegisterPage(),
    ),
    // '/dashboard' sekarang membuka HomePage (3 menu di bawah)
    GetPage(
      name: '/dashboard',
      page: () => const HomePage(),
    ),
  ];
}