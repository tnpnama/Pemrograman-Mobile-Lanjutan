import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'routes/app_pages.dart';

import 'package:get_storage/get_storage.dart';

void main() async {
  await GetStorage.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final box = GetStorage();
    String? token = box.read('token');
    return GetMaterialApp(
      title: 'GetX Navigation',
      debugShowCheckedModeBanner: false,
      // Perbaikan: sebelumnya '/home' (route itu tidak ada) -> '/dashboard'
      initialRoute: token != null ? '/dashboard' : AppPages.initial,
      getPages: AppPages.routes,
    );
  }
}