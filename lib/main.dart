import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/config/app_config.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'core/network/dio_client.dart';
import 'core/services/voice_service.dart';
import 'core/storage/local_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initServices();
  runApp(const SpeakMateApp());
}

Future<void> initServices() async {
  await Get.putAsync<LocalStorageService>(() => LocalStorageService().init());
  Get.put<DioClient>(DioClient().init());
  await Get.putAsync<VoiceService>(() => VoiceService().init());
}

class SpeakMateApp extends StatelessWidget {
  const SpeakMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = Get.find<LocalStorageService>();

    return GetMaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: storage.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
    );
  }
}
