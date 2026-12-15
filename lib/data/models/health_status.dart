class HealthStatus {
  final String status;
  final String appName;
  final String version;
  final String environment;
  final bool databaseConnected;
  final bool geminiConfigured;
  final String timestamp;

  const HealthStatus({
    required this.status,
    required this.appName,
    required this.version,
    required this.environment,
    required this.databaseConnected,
    required this.geminiConfigured,
    required this.timestamp,
  });

  bool get isHealthy => status == 'ok' && databaseConnected;

  factory HealthStatus.fromJson(Map<String, dynamic> json) {
    return HealthStatus(
      status: json['status']?.toString() ?? 'unknown',
      appName: json['app_name']?.toString() ?? 'SpeakMate AI Backend',
      version: json['version']?.toString() ?? '1.0.0',
      environment: json['environment']?.toString() ?? 'development',
      databaseConnected: json['database_connected'] == true,
      geminiConfigured: json['gemini_configured'] == true,
      timestamp: json['timestamp']?.toString() ?? '',
    );
  }
}
