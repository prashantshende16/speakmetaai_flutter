import '../../core/network/dio_client.dart';
import '../models/health_status.dart';

class HealthRepository {
  final DioClient _client;

  HealthRepository(this._client);

  Future<HealthStatus> checkHealth() async {
    final response = await _client.get<Map<String, dynamic>>('/api/health');
    final data = response.data ?? <String, dynamic>{};
    return HealthStatus.fromJson(data);
  }
}
