import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../core/network/dio_client.dart';
import '../../data/repositories/health_repository.dart';
import '../../data/repositories/profile_repository.dart';

class SplashController extends GetxController {
  final DioClient _dioClient = Get.find<DioClient>();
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
    bool needsOnboarding = false;
    try {
      final health = await _healthRepository.checkHealth();
      isConnected.value = health.isHealthy;
      statusText.value = health.isHealthy
          ? 'Connected to SpeakMate AI'
          : 'Backend database unavailable';

      if (health.isHealthy) {
        try {
          final profile = await _profileRepository.getProfile();
          needsOnboarding = !profile.onboardingCompleted;
        } catch (_) {
          // 404 means user hasn't completed onboarding yet.
          needsOnboarding = true;
        }
      }
    } catch (_) {
      isConnected.value = false;
      statusText.value = 'Backend offline – configure in Profile > Settings';
    }

    await Future.delayed(const Duration(milliseconds: 700));
    Get.offAllNamed(needsOnboarding ? AppRoutes.onboarding : AppRoutes.home);
  }
}
