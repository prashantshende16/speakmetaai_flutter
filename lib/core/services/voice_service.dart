import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceService extends GetxService {
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  final isListening = false.obs;
  final isSpeaking = false.obs;
  final recognizedText = ''.obs;
  final speechAvailable = false.obs;
  final lastError = RxnString();

  Future<VoiceService> init() async {
    await _tts.setLanguage('en-IN');
    await _tts.setSpeechRate(0.46);
    await _tts.setPitch(1.0);

    _tts.setStartHandler(() => isSpeaking.value = true);
    _tts.setCompletionHandler(() => isSpeaking.value = false);
    _tts.setCancelHandler(() => isSpeaking.value = false);
    _tts.setErrorHandler((_) => isSpeaking.value = false);

    return this;
  }

  Future<bool> ensureMicPermission() async {
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      lastError.value =
          'Microphone permission is required for voice practice. Please enable it in Android Settings.';
      return false;
    }
    return true;
  }

  Future<bool> startListening({
    String localeId = 'en_IN',
    required void Function(String text, bool isFinal) onResult,
  }) async {
    lastError.value = null;
    final granted = await ensureMicPermission();
    if (!granted) return false;

    if (!speechAvailable.value) {
      speechAvailable.value = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            isListening.value = false;
          }
        },
        onError: (err) {
          isListening.value = false;
          lastError.value = err.errorMsg;
        },
      );
    }

    if (!speechAvailable.value) {
      lastError.value =
          'Speech recognition is unavailable on this device. You can type your sentence below.';
      return false;
    }

    await stopSpeaking();
    recognizedText.value = '';
    isListening.value = true;

    await _speech.listen(
      localeId: localeId,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 4),
      onResult: (result) {
        recognizedText.value = result.recognizedWords;
        onResult(result.recognizedWords, result.finalResult);
      },
    );
    return true;
  }

  Future<void> stopListening() async {
    if (isListening.value) {
      await _speech.stop();
      isListening.value = false;
    }
  }

  Future<void> speak(String text, {String language = 'en-IN'}) async {
    if (text.trim().isEmpty) return;
    await _tts.setLanguage(language);
    isSpeaking.value = true;
    await _tts.speak(text);
  }

  Future<void> stopSpeaking() async {
    await _tts.stop();
    isSpeaking.value = false;
  }
}
