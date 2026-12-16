import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:speakmate_ai/core/network/dio_client.dart';
import 'package:speakmate_ai/core/storage/local_storage_service.dart';
import 'package:speakmate_ai/modules/auth/auth_controller.dart';
import 'package:speakmate_ai/modules/auth/auth_view.dart';
import 'package:speakmate_ai/modules/onboarding/onboarding_controller.dart';
import 'package:speakmate_ai/modules/onboarding/onboarding_view.dart';
import 'package:speakmate_ai/modules/settings/backend_settings_controller.dart';
import 'package:speakmate_ai/modules/settings/backend_settings_view.dart';

void main() {
  setUp(() async {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
    await Get.putAsync<LocalStorageService>(() => LocalStorageService().init());
    Get.put<DioClient>(DioClient().init());
    Get.lazyPut<AuthController>(() => AuthController());
    Get.lazyPut<BackendSettingsController>(() => BackendSettingsController());
    Get.lazyPut<OnboardingController>(() => OnboardingController());
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('BackendSettingsView renders URL input and test button',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const GetMaterialApp(
        home: BackendSettingsView(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Backend Connection Settings'), findsOneWidget);
    expect(find.text('Local Wi-Fi Server URL'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Save & Test Connection'), findsOneWidget);
  });

  testWidgets('AuthView renders Create Account and Sign In options',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const GetMaterialApp(
        home: AuthView(),
      ),
    );

    expect(find.text('Create Your Account'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Email or Username'), findsOneWidget);
  });

  testWidgets('OnboardingView renders step 1 with name and native language',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const GetMaterialApp(
        home: OnboardingView(),
      ),
    );

    expect(find.text('Welcome to SpeakMate AI'), findsOneWidget);
    expect(find.text('Step 1 of 3'), findsOneWidget);
    expect(find.text('Your Native Language'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });
}
