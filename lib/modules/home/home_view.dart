import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../data/models/dashboard_data.dart';
import 'home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        final tab = controller.currentTabIndex.value;
        switch (tab) {
          case 0:
            return _DashboardTab(controller: controller);
          case 1:
            return _PracticeTab(controller: controller);
          case 2:
            return _LearnRoadmapTab(controller: controller);
          case 3:
            return _ProgressTab(controller: controller);
          case 4:
            return _ProfileTab(controller: controller);
          default:
            return _DashboardTab(controller: controller);
        }
      }),
      bottomNavigationBar: Obx(
        () => NavigationBar(
          selectedIndex: controller.currentTabIndex.value,
          onDestinationSelected: (index) =>
              controller.currentTabIndex.value = index,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.mic_none), selectedIcon: Icon(Icons.mic), label: 'Practice'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Learn'),
            NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'Progress'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  final HomeController controller;
  const _DashboardTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final dash = controller.dashboard.value;
      final isOnline = controller.isBackendOnline.value;
      final isLoading = controller.isLoading.value;
      final error = controller.errorMessage.value;

      return Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dash != null
                    ? '${controller.greeting}, ${dash.userName}'
                    : '${controller.greeting}!',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              if (dash != null)
                Text(
                  '${dash.englishLevel} • ${dash.learningGoal}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: isOnline
                  ? 'Backend Connected'
                  : 'Backend Offline – Tap to Configure',
              icon: Icon(
                isOnline ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
                color: isOnline ? Colors.green : theme.colorScheme.error,
              ),
              onPressed: () async {
                await Get.toNamed(AppRoutes.backendSettings);
                controller.loadDashboard();
              },
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: controller.loadDashboard,
          child: isLoading && dash == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (error != null)
                      _OfflineBanner(
                        message: error,
                        onConfigure: () async {
                          await Get.toNamed(AppRoutes.backendSettings);
                          controller.loadDashboard();
                        },
                      ),
                    if (dash != null) ...[
                      _JourneyRoadmapCard(
                        journey: dash.journey,
                        onContinue: () => controller.currentTabIndex.value = 2,
                      ),
                      const SizedBox(height: 16),
                      _StatsGrid(dash: dash),
                      const SizedBox(height: 20),
                    ],
                    Text(
                      'Start Practicing',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _ActionGrid(controller: controller),
                  ],
                ),
        ),
      );
    });
  }
}

class _OfflineBanner extends StatelessWidget {
  final String message;
  final VoidCallback onConfigure;
  const _OfflineBanner({required this.message, required this.onConfigure});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.errorContainer,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(Icons.wifi_off, color: theme.colorScheme.error),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: theme.colorScheme.onErrorContainer, fontSize: 13),
              ),
            ),
            TextButton(onPressed: onConfigure, child: const Text('Fix')),
          ],
        ),
      ),
    );
  }
}

class _JourneyRoadmapCard extends StatelessWidget {
  final JourneySummary journey;
  final VoidCallback onContinue;

  const _JourneyRoadmapCard({
    required this.journey,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.55),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  label: Text('Day ${journey.currentDay} of ${journey.totalDays}'),
                  visualDensity: VisualDensity.compact,
                ),
                Text(
                  '${journey.completedSteps}/${journey.totalSteps} Steps',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              journey.chapterTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${journey.remainingSteps} steps remaining in Chapter ${journey.chapterNumber} • Next: ${journey.nextStepTitle}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: journey.progressRatio,
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onContinue,
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Continue Previous Lesson'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  final DashboardData dash;
  const _StatsGrid({required this.dash});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.9,
      children: [
        _StatTile(
          icon: Icons.timer_outlined,
          label: 'Today\'s Goal',
          value: '${dash.todayMinutes} / ${dash.dailyGoalMinutes} min',
        ),
        _StatTile(
          icon: Icons.local_fire_department_outlined,
          label: 'Learning Streak',
          value: '${dash.currentStreakDays} days',
        ),
        _StatTile(
          icon: Icons.chat_bubble_outline,
          label: 'Conversations',
          value: '${dash.totalConversations} sessions',
        ),
        _StatTile(
          icon: Icons.auto_stories_outlined,
          label: 'Words Learned',
          value: '${dash.wordsLearned} words',
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    value,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionGrid extends StatelessWidget {
  final HomeController controller;
  const _ActionGrid({required this.controller});

  @override
  Widget build(BuildContext context) {
    final actions = [
      (
        Icons.mic_rounded,
        'Start Speaking Practice',
        'Talk with AI Coach',
        () async {
          await Get.toNamed(AppRoutes.conversation);
          controller.loadDashboard();
        },
      ),
      (
        Icons.school_rounded,
        'Daily English Lesson',
        '7-Day Guided Steps',
        () => controller.currentTabIndex.value = 2,
      ),
      (
        Icons.groups_rounded,
        'Real-Life Conversation',
        'Office & Daily Roleplay',
        () async {
          await Get.toNamed(AppRoutes.conversation, arguments: {'topic': 'Office & Work Updates'});
          controller.loadDashboard();
        },
      ),
      (
        Icons.work_outline_rounded,
        'Interview Preparation',
        'Practice HR & Tech Q&A',
        () async {
          await Get.toNamed(AppRoutes.conversation, arguments: {'topic': 'Job Interview Practice'});
          controller.loadDashboard();
        },
      ),
      (
        Icons.translate_rounded,
        'Marathi to English',
        'Speak Marathi -> English',
        () async {
          await Get.toNamed(AppRoutes.translation, arguments: {'language': 'Marathi'});
          controller.loadDashboard();
        },
      ),
      (
        Icons.g_translate_rounded,
        'Hindi to English',
        'Speak Hindi -> English',
        () async {
          await Get.toNamed(AppRoutes.translation, arguments: {'language': 'Hindi'});
          controller.loadDashboard();
        },
      ),
      (
        Icons.spellcheck_rounded,
        'Sentence Correction',
        'Fix Grammar & Tenses',
        () async {
          await Get.toNamed(AppRoutes.correction);
          controller.loadDashboard();
        },
      ),
      (
        Icons.bar_chart_rounded,
        'My Learning Progress',
        'Streaks & Mistakes',
        () => controller.currentTabIndex.value = 3,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.35,
      ),
      itemBuilder: (context, index) {
        final item = actions[index];
        final theme = Theme.of(context);
        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: item.$4,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Icon(item.$1, size: 20, color: theme.colorScheme.primary),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.$2,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        item.$3,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PracticeTab extends StatelessWidget {
  final HomeController controller;
  const _PracticeTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        'AI Voice Conversation',
        'Talk naturally with AI and get live corrections',
        Icons.mic,
        () async {
          await Get.toNamed(AppRoutes.conversation);
          controller.loadDashboard();
        },
      ),
      (
        'Sentence Correction',
        'Check English, Marathi, or Hindi sentences + Common Mistakes',
        Icons.spellcheck,
        () async {
          await Get.toNamed(AppRoutes.correction);
          controller.loadDashboard();
        },
      ),
      (
        'Marathi to English',
        'Speak or type Marathi and learn natural English',
        Icons.translate,
        () async {
          await Get.toNamed(AppRoutes.translation, arguments: {'language': 'Marathi'});
          controller.loadDashboard();
        },
      ),
      (
        'Hindi to English',
        'Speak or type Hindi and learn natural English',
        Icons.g_translate,
        () async {
          await Get.toNamed(AppRoutes.translation, arguments: {'language': 'Hindi'});
          controller.loadDashboard();
        },
      ),
      (
        'Office & Work Roleplay',
        'Practice workplace updates, meetings & colleagues',
        Icons.groups,
        () async {
          await Get.toNamed(AppRoutes.conversation, arguments: {'topic': 'Office & Work Updates'});
          controller.loadDashboard();
        },
      ),
      (
        'Interview Preparation',
        'Practice HR & technical answers with AI feedback',
        Icons.work_outline,
        () async {
          await Get.toNamed(AppRoutes.conversation, arguments: {'topic': 'Job Interview Practice'});
          controller.loadDashboard();
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Practice Hub')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = items[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(child: Icon(item.$3)),
              title: Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(item.$2),
              trailing: const Icon(Icons.chevron_right),
              onTap: item.$4,
            ),
          );
        },
      ),
    );
  }
}

class _LearnRoadmapTab extends StatelessWidget {
  final HomeController controller;
  const _LearnRoadmapTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('7-Day Learning Roadmap')),
      body: Obx(() {
        final dash = controller.dashboard.value;
        if (dash == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.5),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dash.journey.chapterTitle,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${dash.journey.completedSteps} of ${dash.journey.totalSteps} steps completed • ${dash.journey.remainingSteps} remaining before Chapter 2',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            ...dash.roadmapDays.map((day) {
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: day.isUnlocked
                        ? theme.colorScheme.primaryContainer
                        : theme.colorScheme.surfaceContainerHighest,
                    child: Icon(
                      day.isCompleted
                          ? Icons.check
                          : (day.isUnlocked ? Icons.play_arrow : Icons.lock_outline),
                    ),
                  ),
                  title: Text(
                    'Day ${day.dayNumber}: ${day.title}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('${day.description}\n${day.completedSteps}/${day.totalSteps} steps'),
                  isThreeLine: true,
                  trailing: day.isUnlocked
                      ? const Icon(Icons.chevron_right)
                      : const Text('Locked', style: TextStyle(fontSize: 12)),
                ),
              );
            }),
          ],
        );
      }),
    );
  }
}

class _ProgressTab extends StatelessWidget {
  final HomeController controller;
  const _ProgressTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Learning Progress')),
      body: Obx(() {
        final dash = controller.dashboard.value;
        if (dash == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _StatsGrid(dash: dash),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.trending_up),
                title: const Text('Weekly Goal Progress'),
                subtitle: Text('${dash.weeklyProgressPercent}% of weekly target completed'),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.error_outline),
                title: const Text('My Common Mistakes'),
                subtitle: Text('${dash.commonMistakesCount} tracked corrections so far'),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  final HomeController controller;
  const _ProfileTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: Obx(() {
        final dash = controller.dashboard.value;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (dash != null)
              Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(dash.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${dash.nativeLanguage} Speaker • ${dash.englishLevel} • ${dash.dailyGoalMinutes} min/day'),
                ),
              ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.dark_mode_outlined),
                    title: const Text('Dark Theme'),
                    value: controller.isDarkMode.value,
                    onChanged: controller.toggleDarkMode,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.edit_outlined),
                    title: const Text('Update Onboarding Preferences'),
                    subtitle: const Text('Change language, level, goal & daily minutes'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Get.toNamed(AppRoutes.onboarding),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.settings_ethernet),
                    title: const Text('Backend Connection Settings'),
                    subtitle: const Text('Configure local Wi-Fi server IP & test health'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      await Get.toNamed(AppRoutes.backendSettings);
                      controller.loadDashboard();
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text('Log Out', style: TextStyle(color: Colors.red)),
                    subtitle: const Text('Switch or register a different account'),
                    onTap: controller.logout,
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
