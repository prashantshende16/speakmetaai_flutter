class AppConfig {
  AppConfig._();

  static const String appName = 'SpeakMate AI';
  static const String appTagline = 'Your Personal English Coach';

  /// Default backend URL; can be changed anytime in Backend Connection Settings.
  static const String defaultBackendUrl = 'http://192.168.10.124:8000';

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
