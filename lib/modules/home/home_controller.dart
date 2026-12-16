import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/local_storage_service.dart';
import '../../data/models/dashboard_data.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/health_repository.dart';
import '../../data/repositories/profile_repository.dart';

class HomeController extends GetxController {
  final DioClient _dioClient = Get.find<DioClient>();
  final LocalStorageService _storage = Get.find<LocalStorageService>();
  late final ProfileRepository _profileRepo = ProfileRepository(_dioClient);
  late final HealthRepository _healthRepo = HealthRepository(_dioClient);
  late final AuthRepository _authRepo = AuthRepository(_dioClient, _storage);

  final currentTabIndex = 0.obs;
  final isLoading = true.obs;
  final isBackendOnline = false.obs;
  final errorMessage = RxnString();
  final dashboard = Rxn<DashboardData>();

  // Profile / Settings reactive state
  final isSavingSettings = false.obs;
  final isDarkMode = false.obs;

  @override
  void onInit() {
    super.onInit();
    isDarkMode.value = _storage.isDarkMode;
    loadDashboard();
  }

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Future<void> loadDashboard() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final health = await _healthRepo.checkHealth();
      isBackendOnline.value = health.isHealthy;
      dashboard.value = await _profileRepo.getDashboard();
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleDarkMode(bool value) async {
    isDarkMode.value = value;
    await _storage.setDarkMode(value);
    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
    try {
      await _profileRepo.updateSettings({'theme_mode': value ? 'dark' : 'light'});
    } catch (_) {
      // Theme still applies locally even if backend is temporarily offline.
    }
  }

  Future<void> updatePreference(Map<String, dynamic> payload) async {
    isSavingSettings.value = true;
    try {
      await _profileRepo.updateSettings(payload);
      await loadDashboard();
      Get.snackbar(
        'Saved',
        'Your learning preferences have been updated.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSavingSettings.value = false;
    }
  }

  Future<void> logout() async {
    await _authRepo.logout();
    Get.offAllNamed(AppRoutes.auth);
  }
}
