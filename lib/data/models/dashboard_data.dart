class JourneySummary {
  final int chapterNumber;
  final String chapterTitle;
  final int currentDay;
  final int totalDays;
  final int completedSteps;
  final int totalSteps;
  final int remainingSteps;
  final String nextStepTitle;
  final int? nextLessonId;

  const JourneySummary({
    required this.chapterNumber,
    required this.chapterTitle,
    required this.currentDay,
    required this.totalDays,
    required this.completedSteps,
    required this.totalSteps,
    required this.remainingSteps,
    required this.nextStepTitle,
    this.nextLessonId,
  });

  double get progressRatio =>
      totalSteps > 0 ? (completedSteps / totalSteps).clamp(0.0, 1.0) : 0.0;

  factory JourneySummary.fromJson(Map<String, dynamic> json) {
    return JourneySummary(
      chapterNumber: (json['chapter_number'] as num?)?.toInt() ?? 1,
      chapterTitle: json['chapter_title']?.toString() ?? 'Chapter 1: 7-Day Foundation',
      currentDay: (json['current_day'] as num?)?.toInt() ?? 1,
      totalDays: (json['total_days'] as num?)?.toInt() ?? 7,
      completedSteps: (json['completed_steps'] as num?)?.toInt() ?? 0,
      totalSteps: (json['total_steps'] as num?)?.toInt() ?? 30,
      remainingSteps: (json['remaining_steps'] as num?)?.toInt() ?? 30,
      nextStepTitle: json['next_step_title']?.toString() ?? 'Greetings & Polite Starters',
      nextLessonId: (json['next_lesson_id'] as num?)?.toInt(),
    );
  }
}

class RoadmapDaySummary {
  final int dayNumber;
  final String title;
  final String description;
  final int totalSteps;
  final int completedSteps;
  final bool isUnlocked;

  const RoadmapDaySummary({
    required this.dayNumber,
    required this.title,
    required this.description,
    required this.totalSteps,
    required this.completedSteps,
    required this.isUnlocked,
  });

  bool get isCompleted => totalSteps > 0 && completedSteps >= totalSteps;

  factory RoadmapDaySummary.fromJson(Map<String, dynamic> json) {
    return RoadmapDaySummary(
      dayNumber: (json['day_number'] as num?)?.toInt() ?? 1,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      totalSteps: (json['total_steps'] as num?)?.toInt() ?? 0,
      completedSteps: (json['completed_steps'] as num?)?.toInt() ?? 0,
      isUnlocked: json['is_unlocked'] == true,
    );
  }
}

class DashboardData {
  final String userName;
  final String nativeLanguage;
  final String englishLevel;
  final String learningGoal;
  final int dailyGoalMinutes;
  final int todayMinutes;
  final int currentStreakDays;
  final int longestStreakDays;
  final double weeklyProgressPercent;
  final int totalConversations;
  final int commonMistakesCount;
  final int wordsLearned;
  final JourneySummary journey;
  final List<RoadmapDaySummary> roadmapDays;

  const DashboardData({
    required this.userName,
    required this.nativeLanguage,
    required this.englishLevel,
    required this.learningGoal,
    required this.dailyGoalMinutes,
    required this.todayMinutes,
    required this.currentStreakDays,
    required this.longestStreakDays,
    required this.weeklyProgressPercent,
    required this.totalConversations,
    required this.commonMistakesCount,
    required this.wordsLearned,
    required this.journey,
    required this.roadmapDays,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final daysJson = (json['roadmap_days'] as List<dynamic>?) ?? [];
    return DashboardData(
      userName: json['user_name']?.toString() ?? 'Learner',
      nativeLanguage: json['native_language']?.toString() ?? 'Marathi',
      englishLevel: json['english_level']?.toString() ?? 'Beginner',
      learningGoal: json['learning_goal']?.toString() ?? 'Daily Communication',
      dailyGoalMinutes: (json['daily_goal_minutes'] as num?)?.toInt() ?? 20,
      todayMinutes: (json['today_minutes'] as num?)?.toInt() ?? 0,
      currentStreakDays: (json['current_streak_days'] as num?)?.toInt() ?? 0,
      longestStreakDays: (json['longest_streak_days'] as num?)?.toInt() ?? 0,
      weeklyProgressPercent:
          (json['weekly_progress_percent'] as num?)?.toDouble() ?? 0.0,
      totalConversations: (json['total_conversations'] as num?)?.toInt() ?? 0,
      commonMistakesCount: (json['common_mistakes_count'] as num?)?.toInt() ?? 0,
      wordsLearned: (json['words_learned'] as num?)?.toInt() ?? 0,
      journey: JourneySummary.fromJson(
        (json['journey'] as Map<String, dynamic>?) ?? {},
      ),
      roadmapDays: daysJson
          .whereType<Map<String, dynamic>>()
          .map(RoadmapDaySummary.fromJson)
          .toList(),
    );
  }
}
