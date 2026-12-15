class LearningPreference {
  final String preferredAiVoice;
  final String preferredExplanationLanguage;
  final String speechRate;
  final bool autoSpeakAi;
  final String defaultConversationMode;

  const LearningPreference({
    required this.preferredAiVoice,
    required this.preferredExplanationLanguage,
    required this.speechRate,
    required this.autoSpeakAi,
    required this.defaultConversationMode,
  });

  factory LearningPreference.fromJson(Map<String, dynamic> json) {
    return LearningPreference(
      preferredAiVoice: json['preferred_ai_voice']?.toString() ?? 'en-IN-default',
      preferredExplanationLanguage:
          json['preferred_explanation_language']?.toString() ?? 'Marathi',
      speechRate: json['speech_rate']?.toString() ?? 'normal',
      autoSpeakAi: json['auto_speak_ai'] ?? true,
      defaultConversationMode:
          json['default_conversation_mode']?.toString() ?? 'voice',
    );
  }
}

class UserProfile {
  final int id;
  final String name;
  final String nativeLanguage;
  final String englishLevel;
  final String learningGoal;
  final int dailyPracticeMinutes;
  final bool onboardingCompleted;
  final LearningPreference? preferences;

  const UserProfile({
    required this.id,
    required this.name,
    required this.nativeLanguage,
    required this.englishLevel,
    required this.learningGoal,
    required this.dailyPracticeMinutes,
    required this.onboardingCompleted,
    this.preferences,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: (json['id'] as num?)?.toInt() ?? 1,
      name: json['name']?.toString() ?? 'Learner',
      nativeLanguage: json['native_language']?.toString() ?? 'Marathi',
      englishLevel: json['english_level']?.toString() ?? 'Beginner',
      learningGoal: json['learning_goal']?.toString() ?? 'Daily Communication',
      dailyPracticeMinutes: (json['daily_practice_minutes'] as num?)?.toInt() ?? 20,
      onboardingCompleted: json['onboarding_completed'] == true,
      preferences: json['preferences'] is Map<String, dynamic>
          ? LearningPreference.fromJson(json['preferences'] as Map<String, dynamic>)
          : null,
    );
  }
}
