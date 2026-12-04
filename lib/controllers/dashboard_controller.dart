import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../binding/dashboard.dart';

class DashboardController extends GetxController {
  final tempstorage = GetStorage();
  final token = "".obs;
  final username = "".obs;
  final email = "".obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final totalUser = 0.obs;
  final totalRuangan = 0.obs;
  final totalBooking = 0.obs;
  final ruanganTersedia = 0.obs;

  @override
  void onInit() {
    super.onInit();
    token.value = tempstorage.read('token') ?? '';
    username.value = tempstorage.read('username') ?? '';
    email.value = tempstorage.read('email') ?? '';
    dashboard();
  }

  Future<void> dashboard() async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/api/dashboard'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer ${token.value}',
        },
      );

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body) as Map<String, dynamic>;
        final dashboardJson = responseBody['data'] is Map<String, dynamic>
            ? responseBody['data'] as Map<String, dynamic>
            : responseBody;
        final data = DashboardModel.fromJson(dashboardJson);

        totalUser.value = data.totalUser;
        totalRuangan.value = data.totalRuangan;
        totalBooking.value = data.totalBooking;
        ruanganTersedia.value = data.ruanganTersedia;
      } else if (response.statusCode == 401) {
        await logout();
      } else {
        errorMessage.value =
            'Gagal memuat dashboard (${response.statusCode}). Silakan coba lagi.';
      }
    } catch (e) {
      errorMessage.value = 'Server tidak dapat dihubungi.';
      Get.snackbar(
        'Error',
        errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await tempstorage.erase();
    Get.offAllNamed('/login');
  }
}