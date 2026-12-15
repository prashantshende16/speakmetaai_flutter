import '../../core/network/dio_client.dart';
import '../models/ai_models.dart';

class AiRepository {
  final DioClient _client;

  AiRepository(this._client);

  Future<ConversationTurn> startConversation({
    required String topic,
    String scenarioType = 'free',
    String mode = 'voice',
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/api/conversation/start',
      data: {
        'topic': topic,
        'scenario_type': scenarioType,
        'mode': mode,
      },
    );
    return ConversationTurn.fromJson(response.data ?? {});
  }

  Future<ConversationTurn> sendConversationMessage({
    required int sessionId,
    required String userMessage,
    String? mode,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/api/conversation/message',
      data: {
        'session_id': sessionId,
        'user_message': userMessage,
        if (mode != null) 'mode': mode,
      },
    );
    return ConversationTurn.fromJson(response.data ?? {});
  }

  Future<void> endConversation({
    required int sessionId,
    required int durationSeconds,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/conversation/end',
      data: {
        'session_id': sessionId,
        'duration_seconds': durationSeconds,
      },
    );
  }

  Future<CorrectionResult> checkSentence({
    required String sentence,
    String inputLanguage = 'English',
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/api/correction/check',
      data: {
        'sentence': sentence,
        'input_language': inputLanguage,
      },
    );
    return CorrectionResult.fromJson(response.data ?? {});
  }

  Future<List<CorrectionResult>> getCorrectionHistory() async {
    final response = await _client.get<List<dynamic>>('/api/correction/history');
    final list = response.data ?? [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(CorrectionResult.fromJson)
        .toList();
  }

  Future<List<CommonMistakeItem>> getCommonMistakes() async {
    final response =
        await _client.get<List<dynamic>>('/api/correction/common-mistakes');
    final list = response.data ?? [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(CommonMistakeItem.fromJson)
        .toList();
  }

  Future<TranslationResult> translateSentence({
    required String sentence,
    required String sourceLanguage,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/api/translation',
      data: {
        'sentence': sentence,
        'source_language': sourceLanguage,
      },
    );
    return TranslationResult.fromJson(response.data ?? {});
  }

  Future<void> saveFavouriteSentence({
    required String englishSentence,
    required String nativeSentence,
    required String nativeLanguage,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/translation/favourite',
      data: {
        'english_sentence': englishSentence,
        'native_sentence': nativeSentence,
        'native_language': nativeLanguage,
        'source_module': 'translation',
      },
    );
  }
}
