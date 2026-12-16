import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/local_storage_service.dart';
import '../../data/repositories/health_repository.dart';
import '../../data/repositories/profile_repository.dart';

class SplashController extends GetxController {
  final DioClient _dioClient = Get.find<DioClient>();
  final LocalStorageService _storage = Get.find<LocalStorageService>();
  late final HealthRepository _healthRepository = HealthRepository(_dioClient);
  late final ProfileRepository _profileRepository = ProfileRepository(_dioClient);

  final statusText = 'Connecting to SpeakMate AI...'.obs;
  final isConnected = false.obs;

  @override
  void onReady() {
    super.onReady();
    _checkBackendAndNavigate();
  }

  Future<void> _checkBackendAndNavigate() async {
    String targetRoute = AppRoutes.auth;

    try {
      final health = await _healthRepository.checkHealth();
      isConnected.value = health.isHealthy;
      statusText.value = health.isHealthy
          ? 'Connected to SpeakMate AI'
          : 'Backend database unavailable';

      if (health.isHealthy) {
        final token = _storage.authToken;
        if (token == null) {
          targetRoute = AppRoutes.auth;
        } else {
          try {
            final profile = await _profileRepository.getProfile();
            targetRoute = profile.onboardingCompleted
                ? AppRoutes.home
                : AppRoutes.onboarding;
          } catch (_) {
            // Token invalid/expired -> require fresh login
            await _storage.clearAuthToken();
            targetRoute = AppRoutes.auth;
          }
        }
      }
    } catch (_) {
      isConnected.value = false;
      statusText.value = 'Backend offline – sign in after configuring server';
      targetRoute = _storage.authToken != null ? AppRoutes.home : AppRoutes.auth;
    }

    await Future.delayed(const Duration(milliseconds: 700));
    Get.offAllNamed(targetRoute);
  }
}
