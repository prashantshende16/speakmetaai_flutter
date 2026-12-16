class ConversationTurn {
  final int sessionId;
  final String aiResponse;
  final String? correctedSentence;
  final String? nativeTranslation;
  final String? grammarExplanation;
  final String detectedMistakeType;
  final List<String> suggestedReplies;
  final int totalWordsSpoken;

  const ConversationTurn({
    required this.sessionId,
    required this.aiResponse,
    this.correctedSentence,
    this.nativeTranslation,
    this.grammarExplanation,
    required this.detectedMistakeType,
    this.suggestedReplies = const [],
    required this.totalWordsSpoken,
  });

  factory ConversationTurn.fromJson(Map<String, dynamic> json) {
    final rawReplies = (json['suggested_replies'] as List<dynamic>?) ?? [];
    return ConversationTurn(
      sessionId: (json['session_id'] as num?)?.toInt() ?? 0,
      aiResponse: json['ai_response']?.toString() ?? '',
      correctedSentence: json['corrected_sentence']?.toString(),
      nativeTranslation: json['native_translation']?.toString(),
      grammarExplanation: json['grammar_explanation']?.toString(),
      detectedMistakeType: json['detected_mistake_type']?.toString() ?? 'None',
      suggestedReplies: rawReplies.map((e) => e.toString()).toList(),
      totalWordsSpoken: (json['total_words_spoken'] as num?)?.toInt() ?? 0,
    );
  }
}

class CorrectionResult {
  final int id;
  final String originalSentence;
  final String correctedSentence;
  final String nativeTranslation;
  final String grammarExplanation;
  final String mistakeType;
  final String naturalAlternative;
  final String difficultyLevel;
  final List<String> exampleSentences;
  final String pronunciationTip;
  final bool isCorrectAlready;

  const CorrectionResult({
    required this.id,
    required this.originalSentence,
    required this.correctedSentence,
    required this.nativeTranslation,
    required this.grammarExplanation,
    required this.mistakeType,
    required this.naturalAlternative,
    required this.difficultyLevel,
    required this.exampleSentences,
    required this.pronunciationTip,
    required this.isCorrectAlready,
  });

  factory CorrectionResult.fromJson(Map<String, dynamic> json) {
    final examplesRaw = (json['example_sentences'] as List<dynamic>?) ?? [];
    return CorrectionResult(
      id: (json['id'] as num?)?.toInt() ?? 0,
      originalSentence: json['original_sentence']?.toString() ?? '',
      correctedSentence: json['corrected_sentence']?.toString() ?? '',
      nativeTranslation: json['native_translation']?.toString() ?? '',
      grammarExplanation: json['grammar_explanation']?.toString() ?? '',
      mistakeType: json['mistake_type']?.toString() ?? 'None',
      naturalAlternative: json['natural_alternative']?.toString() ?? '',
      difficultyLevel: json['difficulty_level']?.toString() ?? 'Beginner',
      exampleSentences: examplesRaw.map((e) => e.toString()).toList(),
      pronunciationTip: json['pronunciation_tip']?.toString() ?? '',
      isCorrectAlready: json['is_correct_already'] == true,
    );
  }
}

class CommonMistakeItem {
  final String mistakeType;
  final int count;
  final String latestExample;
  final String latestCorrection;

  const CommonMistakeItem({
    required this.mistakeType,
    required this.count,
    required this.latestExample,
    required this.latestCorrection,
  });

  factory CommonMistakeItem.fromJson(Map<String, dynamic> json) {
    return CommonMistakeItem(
      mistakeType: json['mistake_type']?.toString() ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
      latestExample: json['latest_example']?.toString() ?? '',
      latestCorrection: json['latest_correction']?.toString() ?? '',
    );
  }
}

class WordMeaning {
  final String source;
  final String english;

  const WordMeaning({required this.source, required this.english});

  factory WordMeaning.fromJson(Map<String, dynamic> json) {
    return WordMeaning(
      source: json['source']?.toString() ?? '',
      english: json['english']?.toString() ?? '',
    );
  }
}

class SimilarSentence {
  final String english;
  final String native;

  const SimilarSentence({required this.english, required this.native});

  factory SimilarSentence.fromJson(Map<String, dynamic> json) {
    return SimilarSentence(
      english: json['english']?.toString() ?? '',
      native: json['native']?.toString() ?? '',
    );
  }
}

class TranslationResult {
  final String sourceSentence;
  final String sourceLanguage;
  final String naturalEnglish;
  final List<WordMeaning> wordByWord;
  final String sentenceStructureTip;
  final List<SimilarSentence> similarSentences;
  final String pronunciationTip;

  const TranslationResult({
    required this.sourceSentence,
    required this.sourceLanguage,
    required this.naturalEnglish,
    required this.wordByWord,
    required this.sentenceStructureTip,
    required this.similarSentences,
    required this.pronunciationTip,
  });

  factory TranslationResult.fromJson(Map<String, dynamic> json) {
    final wbw = (json['word_by_word'] as List<dynamic>?) ?? [];
    final sim = (json['similar_sentences'] as List<dynamic>?) ?? [];
    return TranslationResult(
      sourceSentence: json['source_sentence']?.toString() ?? '',
      sourceLanguage: json['source_language']?.toString() ?? 'Marathi',
      naturalEnglish: json['natural_english']?.toString() ?? '',
      wordByWord: wbw
          .whereType<Map<String, dynamic>>()
          .map(WordMeaning.fromJson)
          .toList(),
      sentenceStructureTip: json['sentence_structure_tip']?.toString() ?? '',
      similarSentences: sim
          .whereType<Map<String, dynamic>>()
          .map(SimilarSentence.fromJson)
          .toList(),
      pronunciationTip: json['pronunciation_tip']?.toString() ?? '',
    );
  }
}
