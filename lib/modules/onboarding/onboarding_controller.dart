import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../core/network/dio_client.dart';
import '../../data/repositories/profile_repository.dart';

class OnboardingController extends GetxController {
  final DioClient _dioClient = Get.find<DioClient>();
  late final ProfileRepository _repo = ProfileRepository(_dioClient);

  final currentStep = 0.obs;
  final nameController = TextEditingController();

  final nativeLanguage = 'Marathi'.obs;
  final englishLevel = 'Beginner'.obs;
  final learningGoal = 'Daily Communication'.obs;
  final dailyMinutes = 20.obs;
  final preferredAiVoice = 'en-IN-default'.obs;
  final preferredExplanationLanguage = 'Marathi'.obs;

  final isSubmitting = false.obs;
  final errorMessage = RxnString();

  final List<String> nativeLanguages = const ['Marathi', 'Hindi'];
  final List<String> englishLevels = const ['Beginner', 'Intermediate', 'Advanced'];
  final List<String> learningGoals = const [
    'Daily Communication',
    'Office Communication',
    'Interview',
    'All',
  ];
  final List<int> dailyDurationOptions = const [10, 20, 30, 45];
  final List<String> aiVoiceOptions = const [
    'en-IN-default',
    'en-IN-female',
    'en-IN-male',
    'en-US-warm',
  ];

  @override
  void onClose() {
    nameController.dispose();
    super.onClose();
  }

  void selectNativeLanguage(String lang) {
    nativeLanguage.value = lang;
    if (preferredExplanationLanguage.value != 'English') {
      preferredExplanationLanguage.value = lang;
    }
  }

  void nextStep() {
    errorMessage.value = null;
    if (currentStep.value == 0 && nameController.text.trim().isEmpty) {
      errorMessage.value = 'Please enter your name to personalize your coach.';
      return;
    }
    if (currentStep.value < 2) {
      currentStep.value++;
    } else {
      submitOnboarding();
    }
  }

  void previousStep() {
    errorMessage.value = null;
    if (currentStep.value > 0) {
      currentStep.value--;
    }
  }

  Future<void> submitOnboarding() async {
    isSubmitting.value = true;
    errorMessage.value = null;
    try {
      await _repo.saveProfile(
        name: nameController.text.trim(),
        nativeLanguage: nativeLanguage.value,
        englishLevel: englishLevel.value,
        learningGoal: learningGoal.value,
        dailyPracticeMinutes: dailyMinutes.value,
        preferredAiVoice: preferredAiVoice.value,
        preferredExplanationLanguage: preferredExplanationLanguage.value,
      );
      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isSubmitting.value = false;
    }
  }
}
