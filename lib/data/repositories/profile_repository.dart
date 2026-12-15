import '../../core/network/dio_client.dart';
import '../models/dashboard_data.dart';
import '../models/user_profile.dart';

class ProfileRepository {
  final DioClient _client;

  ProfileRepository(this._client);

  Future<UserProfile> getProfile() async {
    final response = await _client.get<Map<String, dynamic>>('/api/profile');
    return UserProfile.fromJson(response.data ?? {});
  }

  Future<UserProfile> saveProfile({
    required String name,
    required String nativeLanguage,
    required String englishLevel,
    required String learningGoal,
    required int dailyPracticeMinutes,
    required String preferredAiVoice,
    required String preferredExplanationLanguage,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/api/profile',
      data: {
        'name': name,
        'native_language': nativeLanguage,
        'english_level': englishLevel,
        'learning_goal': learningGoal,
        'daily_practice_minutes': dailyPracticeMinutes,
        'preferred_ai_voice': preferredAiVoice,
        'preferred_explanation_language': preferredExplanationLanguage,
      },
    );
    return UserProfile.fromJson(response.data ?? {});
  }

  Future<Map<String, dynamic>> getSettings() async {
    final response = await _client.get<Map<String, dynamic>>('/api/settings');
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> updateSettings(Map<String, dynamic> payload) async {
    final response = await _client.put<Map<String, dynamic>>(
      '/api/settings',
      data: payload,
    );
    return response.data ?? {};
  }

  Future<DashboardData> getDashboard() async {
    final response =
        await _client.get<Map<String, dynamic>>('/api/progress/dashboard');
    return DashboardData.fromJson(response.data ?? {});
  }
}
