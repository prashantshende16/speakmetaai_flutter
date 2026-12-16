import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/local_storage_service.dart';
import '../../data/repositories/auth_repository.dart';

class AuthController extends GetxController {
  final DioClient _dioClient = Get.find<DioClient>();
  final LocalStorageService _storage = Get.find<LocalStorageService>();
  late final AuthRepository _authRepo = AuthRepository(_dioClient, _storage);

  final isRegisterMode = true.obs;
  final isLoading = false.obs;
  final obscurePassword = true.obs;
  final errorMessage = RxnString();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void toggleMode(bool register) {
    isRegisterMode.value = register;
    errorMessage.value = null;
  }

  Future<void> submit() async {
    errorMessage.value = null;
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (isRegisterMode.value && name.isEmpty) {
      errorMessage.value = 'Please enter your name.';
      return;
    }
    if (email.length < 3) {
      errorMessage.value = 'Please enter a valid email or username.';
      return;
    }
    if (password.length < 6) {
      errorMessage.value = 'Password must be at least 6 characters.';
      return;
    }

    isLoading.value = true;
    try {
      final result = isRegisterMode.value
          ? await _authRepo.register(name: name, email: email, password: password)
          : await _authRepo.login(email: email, password: password);

      if (result.user.onboardingCompleted) {
        Get.offAllNamed(AppRoutes.home);
      } else {
        Get.offAllNamed(AppRoutes.onboarding);
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
