import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceService extends GetxService {
  static const MethodChannel _audioChannel =
      MethodChannel('com.speakmate.ai/audio_route');

  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  final isListening = false.obs;
  final isSpeaking = false.obs;
  final recognizedText = ''.obs;
  final speechAvailable = false.obs;
  final lastError = RxnString();

  final isBluetoothConnected = false.obs;
  final isWiredHeadsetConnected = false.obs;
  final bluetoothDeviceName = ''.obs;
  final audioRoute = 'speaker'.obs; // 'speaker' | 'bluetooth' | 'phone'

  List<LocaleName> _supportedLocales = [];

  Future<VoiceService> init() async {
    await _tts.setLanguage('en-IN');
    await _tts.setSpeechRate(0.46);
    await _tts.setPitch(1.0);

    _tts.setStartHandler(() => isSpeaking.value = true);
    _tts.setCompletionHandler(() => isSpeaking.value = false);
    _tts.setCancelHandler(() => isSpeaking.value = false);
    _tts.setErrorHandler((_) => isSpeaking.value = false);

    await refreshAudioStatus();
    return this;
  }

  Future<void> refreshAudioStatus() async {
    try {
      final res = await _audioChannel.invokeMapMethod<String, dynamic>('getAudioStatus');
      if (res != null) {
        _applyAudioStatus(res);
      }
    } catch (_) {
      // Ignore on unsupported platforms or widget tests.
    }
  }

  Future<void> setAudioRoute(String route) async {
    if (route == 'bluetooth') {
      await Permission.bluetoothConnect.request();
    }
    try {
      final res = await _audioChannel.invokeMapMethod<String, dynamic>(
        'setAudioRoute',
        {'route': route},
      );
      if (res != null) {
        _applyAudioStatus(res);
      } else {
        audioRoute.value = route;
      }
    } catch (_) {
      audioRoute.value = route;
    }
  }

  void _applyAudioStatus(Map<String, dynamic> res) {
    isBluetoothConnected.value = res['bluetoothConnected'] == true;
    isWiredHeadsetConnected.value = res['wiredConnected'] == true;
    bluetoothDeviceName.value = res['bluetoothName']?.toString() ?? '';
    final route = res['currentRoute']?.toString();
    if (route != null && route.isNotEmpty) {
      audioRoute.value = route;
    }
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

  String? _resolveLocale(String requestedLocale) {
    if (_supportedLocales.isEmpty) return null;
    final normRequested = requestedLocale.toLowerCase().replaceAll('-', '_');
    for (final loc in _supportedLocales) {
      if (loc.localeId.toLowerCase().replaceAll('-', '_') == normRequested) {
        return loc.localeId;
      }
    }
    final langPrefix = normRequested.split('_').first;
    for (final loc in _supportedLocales) {
      if (loc.localeId.toLowerCase().startsWith(langPrefix)) {
        return loc.localeId;
      }
    }
    return null;
  }

  String _friendlySpeechError(String rawError) {
    switch (rawError) {
      case 'error_no_match':
        return 'Could not hear any clear speech. Speak a bit louder near the mic and try again, or type below.';
      case 'error_speech_timeout':
        return 'No speech detected. Tap the mic and start speaking right away.';
      case 'error_network':
      case 'error_network_timeout':
        return 'Speech recognition needs an internet connection on this device, or you can type below.';
      case 'error_permission':
        return 'Microphone permission denied. Enable it in Android App Settings.';
      case 'error_busy':
        return 'Microphone is busy. Please wait a second and tap again.';
      default:
        return 'Voice input issue ($rawError). Try again or type below.';
    }
  }

  Future<bool> startListening({
    String localeId = 'en_IN',
    Duration pauseFor = const Duration(seconds: 3),
    required void Function(String text, bool isFinal) onResult,
  }) async {
    lastError.value = null;
    await refreshAudioStatus();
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
          if (recognizedText.value.trim().isEmpty) {
            lastError.value = _friendlySpeechError(err.errorMsg);
          }
        },
      );
      if (speechAvailable.value) {
        _supportedLocales = await _speech.locales();
      }
    }

    if (!speechAvailable.value) {
      lastError.value =
          'Speech recognition is unavailable on this device. You can type your sentence below.';
      return false;
    }

    await stopSpeaking();
    recognizedText.value = '';
    isListening.value = true;

    final resolvedLocale = _resolveLocale(localeId);
    await _speech.listen(
      localeId: resolvedLocale,
      listenFor: const Duration(seconds: 45),
      pauseFor: pauseFor,
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: false,
        listenMode: ListenMode.dictation,
      ),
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
