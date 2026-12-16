import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/network/dio_client.dart';
import '../../core/services/voice_service.dart';
import '../../data/repositories/ai_repository.dart';

class ChatEntry {
  final bool isUser;
  final String text;
  final String? correctedSentence;
  final String? nativeTranslation;
  final String? grammarExplanation;
  final String? mistakeType;

  const ChatEntry({
    required this.isUser,
    required this.text,
    this.correctedSentence,
    this.nativeTranslation,
    this.grammarExplanation,
    this.mistakeType,
  });
}

class ConversationController extends GetxController {
  final DioClient _dioClient = Get.find<DioClient>();
  final VoiceService voice = Get.find<VoiceService>();
  late final AiRepository _aiRepo = AiRepository(_dioClient);

  final textController = TextEditingController();
  final scrollController = ScrollController();
  final selectedTopic = 'Daily Life & Introductions'.obs;
  final mode = 'learning'.obs; // 'voice' or 'learning'
  final autoSend = true.obs;
  final sessionId = RxnInt();
  final isStarting = false.obs;
  final isSending = false.obs;
  final errorMessage = RxnString();
  final messages = <ChatEntry>[].obs;
  final suggestedReplies = <String>[].obs;
  DateTime? _sessionStartTime;

  final List<String> topics = const [
    'Daily Life & Introductions',
    'Office & Work Updates',
    'Talking with Friends',
    'Shopping & Restaurant',
    'Phone Conversation',
    'Free Conversation',
  ];

  @override
  void onInit() {
    super.onInit();
    final argTopic = Get.arguments is Map ? Get.arguments['topic']?.toString() : null;
    if (argTopic != null && argTopic.isNotEmpty) {
      selectedTopic.value = argTopic;
    }
    startSession();
  }

  @override
  void onClose() {
    voice.stopListening();
    voice.stopSpeaking();
    textController.dispose();
    scrollController.dispose();
    super.onClose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> startSession() async {
    isStarting.value = true;
    errorMessage.value = null;
    messages.clear();
    _sessionStartTime = DateTime.now();

    try {
      final turn = await _aiRepo.startConversation(
        topic: selectedTopic.value,
        mode: mode.value,
      );
      sessionId.value = turn.sessionId;
      messages.add(
        ChatEntry(
          isUser: false,
          text: turn.aiResponse,
          nativeTranslation: turn.nativeTranslation,
        ),
      );
      suggestedReplies.value = turn.suggestedReplies;
      _scrollToBottom();
      await voice.speak(turn.aiResponse);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isStarting.value = false;
    }
  }

  Future<void> toggleMic() async {
    if (voice.isListening.value) {
      await voice.stopListening();
      final spoken = textController.text.trim();
      if (autoSend.value && spoken.isNotEmpty) {
        await sendMessage(spoken);
      }
      return;
    }

    await voice.startListening(
      localeId: 'en_IN',
      pauseFor: const Duration(seconds: 3),
      onResult: (recognized, isFinal) {
        textController.text = recognized;
        textController.selection = TextSelection.fromPosition(
          TextPosition(offset: textController.text.length),
        );
        if (isFinal && autoSend.value && recognized.trim().isNotEmpty) {
          sendMessage(recognized.trim());
        }
      },
    );
  }

  Future<void> sendMessage(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || sessionId.value == null || isSending.value) return;

    textController.clear();
    errorMessage.value = null;
    isSending.value = true;
    messages.add(ChatEntry(isUser: true, text: text));
    _scrollToBottom();

    try {
      final turn = await _aiRepo.sendConversationMessage(
        sessionId: sessionId.value!,
        userMessage: text,
        mode: mode.value,
      );
      messages.add(
        ChatEntry(
          isUser: false,
          text: turn.aiResponse,
          correctedSentence: turn.correctedSentence,
          nativeTranslation: turn.nativeTranslation,
          grammarExplanation: turn.grammarExplanation,
          mistakeType: turn.detectedMistakeType,
        ),
      );
      suggestedReplies.value = turn.suggestedReplies;
      _scrollToBottom();
      await voice.speak(turn.aiResponse);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isSending.value = false;
    }
  }

  Future<void> repeatLastAiMessage() async {
    for (int i = messages.length - 1; i >= 0; i--) {
      if (!messages[i].isUser) {
        await voice.speak(messages[i].text);
        break;
      }
    }
  }

  Future<void> endSession() async {
    await voice.stopListening();
    await voice.stopSpeaking();
    if (sessionId.value != null && _sessionStartTime != null) {
      final seconds = DateTime.now().difference(_sessionStartTime!).inSeconds;
      try {
        await _aiRepo.endConversation(
          sessionId: sessionId.value!,
          durationSeconds: seconds,
        );
      } catch (_) {}
    }
    Get.back(result: true);
  }
}
