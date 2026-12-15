import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'onboarding_controller.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Welcome to SpeakMate AI'),
      ),
      body: SafeArea(
        child: Obx(() {
          final step = controller.currentStep.value;
          return Column(
            children: [
              LinearProgressIndicator(
                value: (step + 1) / 3,
                minHeight: 6,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      'Step ${step + 1} of 3',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (step == 0) _buildStepOne(theme),
                    if (step == 1) _buildStepTwo(theme),
                    if (step == 2) _buildStepThree(theme),
                    if (controller.errorMessage.value != null) ...[
                      const SizedBox(height: 16),
                      Card(
                        color: theme.colorScheme.errorContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            controller.errorMessage.value!,
                            style: TextStyle(color: theme.colorScheme.onErrorContainer),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    if (step > 0) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: controller.isSubmitting.value
                              ? null
                              : controller.previousStep,
                          child: const Text('Back'),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: controller.isSubmitting.value
                            ? null
                            : controller.nextStep,
                        child: controller.isSubmitting.value
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(step < 2 ? 'Continue' : 'Start Learning'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildStepOne(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Let\'s personalize your English coach',
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Tell us your name and native language so we can explain English clearly.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        TextField(
          controller: controller.nameController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Your Name',
            hintText: 'e.g., Rahul, Priya',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Your Native Language',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          children: controller.nativeLanguages.map((lang) {
            final selected = controller.nativeLanguage.value == lang;
            return ChoiceChip(
              label: Text(lang == 'Marathi' ? 'Marathi (मराठी)' : 'Hindi (हिन्दी)'),
              selected: selected,
              onSelected: (_) => controller.selectNativeLanguage(lang),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStepTwo(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your English level & goal',
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        Text(
          'Current English Level',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: controller.englishLevels.map((lvl) {
            return ChoiceChip(
              label: Text(lvl),
              selected: controller.englishLevel.value == lvl,
              onSelected: (_) => controller.englishLevel.value = lvl,
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        Text(
          'Primary Learning Goal',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        ...controller.learningGoals.map((goal) {
          final selected = controller.learningGoal.value == goal;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              color: selected ? theme.colorScheme.primaryContainer : null,
              child: ListTile(
                title: Text(goal),
                trailing: selected
                    ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
                    : const Icon(Icons.circle_outlined),
                onTap: () => controller.learningGoal.value = goal,
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStepThree(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Daily practice & voice',
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        Text(
          'Daily Practice Goal',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          children: controller.dailyDurationOptions.map((mins) {
            return ChoiceChip(
              label: Text('$mins min/day'),
              selected: controller.dailyMinutes.value == mins,
              onSelected: (_) => controller.dailyMinutes.value = mins,
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        Text(
          'Preferred Explanation Language',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          children: ['Marathi', 'Hindi', 'English'].map((lang) {
            return ChoiceChip(
              label: Text(lang),
              selected: controller.preferredExplanationLanguage.value == lang,
              onSelected: (_) => controller.preferredExplanationLanguage.value = lang,
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        Text(
          'Preferred AI Voice',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: controller.aiVoiceOptions.map((voice) {
            return ChoiceChip(
              label: Text(voice),
              selected: controller.preferredAiVoice.value == voice,
              onSelected: (_) => controller.preferredAiVoice.value = voice,
            );
          }).toList(),
        ),
      ],
    );
  }
}
