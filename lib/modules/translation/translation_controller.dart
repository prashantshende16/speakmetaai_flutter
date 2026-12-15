import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/network/dio_client.dart';
import '../../core/services/voice_service.dart';
import '../../data/models/ai_models.dart';
import '../../data/repositories/ai_repository.dart';

class TranslationController extends GetxController {
  final DioClient _dioClient = Get.find<DioClient>();
  final VoiceService voice = Get.find<VoiceService>();
  late final AiRepository _aiRepo = AiRepository(_dioClient);

  final textController = TextEditingController();
  final sourceLanguage = 'Marathi'.obs;
  final isTranslating = false.obs;
  final isSavedFavourite = false.obs;
  final errorMessage = RxnString();
  final result = Rxn<TranslationResult>();

  @override
  void onInit() {
    super.onInit();
    final argLang = Get.arguments is Map ? Get.arguments['language']?.toString() : null;
    if (argLang == 'Hindi' || argLang == 'Marathi') {
      sourceLanguage.value = argLang!;
    }
  }

  @override
  void onClose() {
    voice.stopListening();
    voice.stopSpeaking();
    textController.dispose();
    super.onClose();
  }

  Future<void> toggleMic() async {
    if (voice.isListening.value) {
      await voice.stopListening();
      return;
    }
    final locale = sourceLanguage.value == 'Marathi' ? 'mr_IN' : 'hi_IN';
    await voice.startListening(
      localeId: locale,
      onResult: (recognized, isFinal) {
        textController.text = recognized;
        if (isFinal && recognized.trim().isNotEmpty) {
          translate();
        }
      },
    );
  }

  Future<void> translate() async {
    final text = textController.text.trim();
    if (text.isEmpty) {
      errorMessage.value = 'Speak or type a ${sourceLanguage.value} sentence first.';
      return;
    }

    isTranslating.value = true;
    isSavedFavourite.value = false;
    errorMessage.value = null;
    try {
      final res = await _aiRepo.translateSentence(
        sentence: text,
        sourceLanguage: sourceLanguage.value,
      );
      result.value = res;
      await voice.speak(res.naturalEnglish);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isTranslating.value = false;
    }
  }

  Future<void> saveToFavourites() async {
    final res = result.value;
    if (res == null || isSavedFavourite.value) return;
    try {
      await _aiRepo.saveFavouriteSentence(
        englishSentence: res.naturalEnglish,
        nativeSentence: res.sourceSentence,
        nativeLanguage: sourceLanguage.value,
      );
      isSavedFavourite.value = true;
      Get.snackbar('Saved', 'Added to Favourite Sentences!', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }
}
