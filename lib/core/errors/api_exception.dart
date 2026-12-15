import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          'Request timed out. Please check if your computer and phone are on the same Wi-Fi.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          'Cannot reach the SpeakMate backend. Make sure the Python server is running and the IP address is correct.',
        );
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode;
        final detail = error.response?.data is Map
            ? error.response?.data['detail']?.toString()
            : null;
        return ApiException(
          detail ?? 'Server returned an error (HTTP ${status ?? 'unknown'}).',
          statusCode: status,
        );
      case DioExceptionType.cancel:
        return const ApiException('Request was cancelled.');
      default:
        return ApiException(error.message ?? 'Unexpected network error.');
    }
  }

  @override
  String toString() => message;
}
