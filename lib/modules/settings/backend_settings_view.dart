import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'backend_settings_controller.dart';

class BackendSettingsView extends GetView<BackendSettingsController> {
  const BackendSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Backend Connection Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Local Wi-Fi Server URL',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Enter the IP address and port where your Python FastAPI backend is running (e.g., http://192.168.10.100:8000).',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller.urlController,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Backend API URL',
                      hintText: 'http://192.168.10.100:8000',
                      prefixIcon: Icon(Icons.dns_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Obx(() {
                    return SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: controller.isChecking.value
                            ? null
                            : controller.saveAndTestConnection,
                        icon: controller.isChecking.value
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.wifi_find),
                        label: Text(
                          controller.isChecking.value
                              ? 'Checking Connection...'
                              : 'Save & Test Connection',
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Obx(() {
            final status = controller.healthStatus.value;
            final error = controller.errorMessage.value;

            if (error != null) {
              return Card(
                color: theme.colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.error_outline, color: theme.colorScheme.error),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          error,
                          style: TextStyle(color: theme.colorScheme.onErrorContainer),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (status != null) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            status.isHealthy ? Icons.check_circle : Icons.warning_amber,
                            color: status.isHealthy ? Colors.green : Colors.orange,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            status.isHealthy ? 'Connected to SpeakMate Backend' : 'Backend Degraded',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      _StatusRow(label: 'Service', value: status.appName),
                      _StatusRow(label: 'Version', value: status.version),
                      _StatusRow(
                        label: 'SQLite Database',
                        value: status.databaseConnected ? 'Connected' : 'Disconnected',
                      ),
                      _StatusRow(
                        label: 'Gemini AI Key',
                        value: status.geminiConfigured ? 'Configured' : 'Not Configured Yet',
                      ),
                    ],
                  ),
                ),
              );
            }

            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatusRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
