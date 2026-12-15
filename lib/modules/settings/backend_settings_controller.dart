import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/errors/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/local_storage_service.dart';
import '../../data/models/health_status.dart';
import '../../data/repositories/health_repository.dart';

class BackendSettingsController extends GetxController {
  final LocalStorageService _storage = Get.find<LocalStorageService>();
  final DioClient _dioClient = Get.find<DioClient>();
  late final HealthRepository _healthRepository = HealthRepository(_dioClient);

  final urlController = TextEditingController();
  final isChecking = false.obs;
  final errorMessage = RxnString();
  final healthStatus = Rxn<HealthStatus>();

  @override
  void onInit() {
    super.onInit();
    urlController.text = _storage.backendUrl;
    testConnection();
  }

  @override
  void onClose() {
    urlController.dispose();
    super.onClose();
  }

  String? validateUrl(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the backend URL (e.g., http://192.168.10.100:8000)';
    }
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      return 'Enter a valid URL starting with http:// or https://';
    }
    return null;
  }

  Future<bool> saveAndTestConnection() async {
    final validation = validateUrl(urlController.text);
    if (validation != null) {
      errorMessage.value = validation;
      return false;
    }

    final normalized = urlController.text.trim();
    await _storage.setBackendUrl(normalized);
    _dioClient.updateBaseUrl(normalized);
    return testConnection();
  }

  Future<bool> testConnection() async {
    isChecking.value = true;
    errorMessage.value = null;

    try {
      final result = await _healthRepository.checkHealth();
      healthStatus.value = result;
      return result.isHealthy;
    } on ApiException catch (e) {
      healthStatus.value = null;
      errorMessage.value = e.message;
      return false;
    } catch (e) {
      healthStatus.value = null;
      errorMessage.value = 'Unexpected error: $e';
      return false;
    } finally {
      isChecking.value = false;
    }
  }
}
