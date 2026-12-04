import 'package:get/get.dart';

class HomeController extends GetxController {
  // 0 = Dashboard, 1 = Ruangan, 2 = Profil
  final currentIndex = 0.obs;

  void changeTab(int index) {
    currentIndex.value = index;
  }
}