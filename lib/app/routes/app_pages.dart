import 'package:get/get.dart';

import '../../modules/auth/auth_controller.dart';
import '../../modules/auth/auth_view.dart';
import '../../modules/conversation/conversation_controller.dart';
import '../../modules/conversation/conversation_view.dart';
import '../../modules/correction/correction_controller.dart';
import '../../modules/correction/correction_view.dart';
import '../../modules/home/home_controller.dart';
import '../../modules/home/home_view.dart';
import '../../modules/onboarding/onboarding_controller.dart';
import '../../modules/onboarding/onboarding_view.dart';
import '../../modules/settings/backend_settings_controller.dart';
import '../../modules/settings/backend_settings_view.dart';
import '../../modules/splash/splash_controller.dart';
import '../../modules/splash/splash_view.dart';
import '../../modules/translation/translation_controller.dart';
import '../../modules/translation/translation_view.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = <GetPage>[
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<SplashController>(() => SplashController());
      }),
    ),
    GetPage(
      name: AppRoutes.auth,
      page: () => const AuthView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<OnboardingController>(() => OnboardingController());
      }),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<HomeController>(() => HomeController());
      }),
    ),
    GetPage(
      name: AppRoutes.backendSettings,
      page: () => const BackendSettingsView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<BackendSettingsController>(() => BackendSettingsController());
      }),
    ),
    GetPage(
      name: AppRoutes.conversation,
      page: () => const ConversationView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ConversationController>(() => ConversationController());
      }),
    ),
    GetPage(
      name: AppRoutes.correction,
      page: () => const CorrectionView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<CorrectionController>(() => CorrectionController());
      }),
    ),
    GetPage(
      name: AppRoutes.translation,
      page: () => const TranslationView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<TranslationController>(() => TranslationController());
      }),
    ),
  ];
}
