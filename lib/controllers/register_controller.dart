import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RegisterController extends GetxController {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final passwordConfirmController = TextEditingController();

  // Chrome/Windows: http://127.0.0.1:8000
  // Emulator Android: http://10.0.2.2:8000
  final String baseUrl = 'http://127.0.0.1:8000/api';

  // State loading (dipakai di tombol lewat Obx)
  final isLoading = false.obs;

  Future<void> register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final passwordConfirm = passwordConfirmController.text;

    // Validasi sederhana di sisi aplikasi (mengikuti aturan di Laravel)
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _showError('Nama, email, dan password wajib diisi');
      return;
    }
    if (password.length < 8) {
      _showError('Password minimal 8 karakter');
      return;
    }
    if (password != passwordConfirm) {
      _showError('Konfirmasi password tidak sama');
      return;
    }

    isLoading.value = true;
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirm,
        }),
      );

      print(response.statusCode);
      print(response.body);

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        // data['access_token'] berisi token Sanctum (bisa disimpan nanti)
        Get.snackbar(
          'Success',
          data['message'] ?? 'Registrasi berhasil',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        // Backend sudah memberi token, jadi user langsung dianggap login.
        // Kalau ingin kembali ke halaman login, ganti dengan Get.offNamed('/login');
        Get.offAllNamed('/login');
      } else if (response.statusCode == 422) {
        // Error validasi Laravel, contoh: email sudah dipakai
        _showError(_firstValidationError(data));
      } else {
        _showError('Registrasi gagal: ${data['message']}');
      }
    } catch (e) {
      print(e);
      _showError('Tidak bisa terhubung ke server');
    } finally {
      isLoading.value = false;
    }
  }
 
  // Ambil pesan error pertama dari format { "errors": { "email": ["..."] } }
  String _firstValidationError(dynamic data) {
    try {
      final errors = data['errors'] as Map<String, dynamic>;
      final firstList = errors.values.first as List;
      return firstList.first.toString();
    } catch (_) {
      return data['message']?.toString() ?? 'Data tidak valid';
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    passwordConfirmController.dispose();
    super.onClose();
  }
}