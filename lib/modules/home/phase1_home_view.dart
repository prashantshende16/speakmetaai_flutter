import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/local_storage_service.dart';
import '../../data/models/health_status.dart';
import '../../data/repositories/health_repository.dart';

class Phase1HomeController extends GetxController {
  final DioClient _dioClient = Get.find<DioClient>();
  final LocalStorageService _storage = Get.find<LocalStorageService>();
  late final HealthRepository _healthRepository = HealthRepository(_dioClient);

  final currentTabIndex = 0.obs;
  final isChecking = false.obs;
  final healthStatus = Rxn<HealthStatus>();
  final errorMessage = RxnString();

  String get currentBackendUrl => _storage.backendUrl;

  @override
  void onInit() {
    super.onInit();
    refreshHealth();
  }

  Future<void> refreshHealth() async {
    isChecking.value = true;
    errorMessage.value = null;
    try {
      healthStatus.value = await _healthRepository.checkHealth();
    } catch (e) {
      healthStatus.value = null;
      errorMessage.value = e.toString();
    } finally {
      isChecking.value = false;
    }
  }
}

class Phase1HomeView extends GetView<Phase1HomeController> {
  const Phase1HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SpeakMate AI'),
        actions: [
          IconButton(
            tooltip: 'Backend Connection Settings',
            icon: const Icon(Icons.settings_ethernet),
            onPressed: () async {
              await Get.toNamed(AppRoutes.backendSettings);
              controller.refreshHealth();
            },
          ),
        ],
      ),
      body: Obx(() {
        final tab = controller.currentTabIndex.value;
        if (tab != 0) {
          const labels = ['Home', 'Practice', 'Learn', 'Progress', 'Profile'];
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.construction_rounded,
                      size: 48, color: theme.colorScheme.primary),
                  const SizedBox(height: 16),
                  Text(
                    '${labels[tab]} Module',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Scheduled for upcoming phases. Phase 1 connectivity is active.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final status = controller.healthStatus.value;
        final error = controller.errorMessage.value;

        return RefreshIndicator(
          onRefresh: controller.refreshHealth,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            status?.isHealthy == true
                                ? Icons.cloud_done_rounded
                                : Icons.cloud_off_rounded,
                            color: status?.isHealthy == true
                                ? Colors.green
                                : theme.colorScheme.error,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              status?.isHealthy == true
                                  ? 'Backend Connected'
                                  : 'Backend Not Connected',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: controller.isChecking.value
                                ? null
                                : controller.refreshHealth,
                            icon: const Icon(Icons.refresh),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Server: ${controller.currentBackendUrl}',
                        style: theme.textTheme.bodySmall,
                      ),
                      if (error != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          error,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () async {
                          await Get.toNamed(AppRoutes.backendSettings);
                          controller.refreshHealth();
                        },
                        icon: const Icon(Icons.tune),
                        label: const Text('Configure Backend URL'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
      bottomNavigationBar: Obx(
        () => NavigationBar(
          selectedIndex: controller.currentTabIndex.value,
          onDestinationSelected: (index) =>
              controller.currentTabIndex.value = index,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.mic_none), label: 'Practice'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Learn'),
            NavigationDestination(icon: Icon(Icons.insights_outlined), label: 'Progress'),
            NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
