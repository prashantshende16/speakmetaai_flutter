import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/network/dio_client.dart';
import '../../core/services/voice_service.dart';
import '../../data/models/ai_models.dart';
import '../../data/repositories/ai_repository.dart';

class CorrectionController extends GetxController {
  final DioClient _dioClient = Get.find<DioClient>();
  final VoiceService voice = Get.find<VoiceService>();
  late final AiRepository _aiRepo = AiRepository(_dioClient);

  final textController = TextEditingController();
  final inputLanguage = 'English'.obs;
  final isChecking = false.obs;
  final errorMessage = RxnString();
  final latestResult = Rxn<CorrectionResult>();
  final history = <CorrectionResult>[].obs;
  final commonMistakes = <CommonMistakeItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadHistoryAndMistakes();
  }

  @override
  void onClose() {
    voice.stopListening();
    voice.stopSpeaking();
    textController.dispose();
    super.onClose();
  }

  Future<void> loadHistoryAndMistakes() async {
    try {
      history.value = await _aiRepo.getCorrectionHistory();
      commonMistakes.value = await _aiRepo.getCommonMistakes();
    } catch (_) {}
  }

  Future<void> toggleMic() async {
    if (voice.isListening.value) {
      await voice.stopListening();
      return;
    }
    final locale = inputLanguage.value == 'Marathi'
        ? 'mr_IN'
        : (inputLanguage.value == 'Hindi' ? 'hi_IN' : 'en_IN');

    await voice.startListening(
      localeId: locale,
      onResult: (recognized, isFinal) {
        textController.text = recognized;
        if (isFinal && recognized.trim().isNotEmpty) {
          checkSentence();
        }
      },
    );
  }

  Future<void> checkSentence() async {
    final text = textController.text.trim();
    if (text.isEmpty) {
      errorMessage.value = 'Please speak or type a sentence to check.';
      return;
    }

    isChecking.value = true;
    errorMessage.value = null;
    try {
      final result = await _aiRepo.checkSentence(
        sentence: text,
        inputLanguage: inputLanguage.value,
      );
      latestResult.value = result;
      await loadHistoryAndMistakes();
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isChecking.value = false;
    }
  }
}
