import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../binding/user.dart';

class ProfileController extends GetxController {
  final storage = GetStorage();
  final user = Rxn<UserModel>();
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUser();
  }

  Future<void> fetchUser() async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final token = storage.read('token') ?? '';
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/api/user'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final json = body['data'] is Map<String, dynamic>
            ? body['data'] as Map<String, dynamic>
            : body;
        user.value = UserModel.fromJson(json);
      } else if (response.statusCode == 401) {
        await logout();
      } else {
        errorMessage.value = 'Gagal memuat profil (${response.statusCode}).';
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
    await storage.erase();
    Get.offAllNamed('/login');
  }
}