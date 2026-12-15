import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'correction_controller.dart';

class CorrectionView extends GetView<CorrectionController> {
  const CorrectionView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sentence Correction'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Check'),
              Tab(text: 'Common Mistakes'),
              Tab(text: 'History'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _CheckTab(controller: controller),
            _CommonMistakesTab(controller: controller),
            _HistoryTab(controller: controller),
          ],
        ),
      ),
    );
  }
}

class _CheckTab extends StatelessWidget {
  final CorrectionController controller;
  const _CheckTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Obx(() {
          return Wrap(
            spacing: 8,
            children: ['English', 'Marathi', 'Hindi'].map((lang) {
              return ChoiceChip(
                label: Text(lang),
                selected: controller.inputLanguage.value == lang,
                onSelected: (_) => controller.inputLanguage.value = lang,
              );
            }).toList(),
          );
        }),
        const SizedBox(height: 12),
        TextField(
          controller: controller.textController,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: 'Speak or type a sentence',
            hintText: 'e.g., I am go office.',
            suffixIcon: Obx(() {
              final listening = controller.voice.isListening.value;
              return IconButton(
                icon: Icon(listening ? Icons.stop_circle : Icons.mic),
                color: listening ? theme.colorScheme.error : theme.colorScheme.primary,
                onPressed: controller.toggleMic,
              );
            }),
          ),
        ),
        const SizedBox(height: 12),
        Obx(() {
          return FilledButton.icon(
            onPressed: controller.isChecking.value ? null : controller.checkSentence,
            icon: controller.isChecking.value
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.spellcheck_rounded),
            label: Text(controller.isChecking.value ? 'Checking...' : 'Check Grammar & Meaning'),
          );
        }),
        const SizedBox(height: 14),
        Obx(() {
          final err = controller.errorMessage.value;
          if (err != null) {
            return Card(
              color: theme.colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(err, style: TextStyle(color: theme.colorScheme.onErrorContainer)),
              ),
            );
          }

          final res = controller.latestResult.value;
          if (res == null) return const SizedBox.shrink();

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Chip(
                        label: Text(res.isCorrectAlready ? 'Already Correct!' : res.mistakeType),
                        backgroundColor: res.isCorrectAlready
                            ? Colors.green.withValues(alpha: 0.15)
                            : theme.colorScheme.primaryContainer,
                      ),
                      IconButton(
                        icon: const Icon(Icons.volume_up_rounded),
                        onPressed: () => controller.voice.speak(res.correctedSentence),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Correct English:', style: theme.textTheme.labelMedium),
                  Text(
                    res.correctedSentence,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),
                  if (res.naturalAlternative.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text('Natural Alternative: ${res.naturalAlternative}'),
                  ],
                  if (res.nativeTranslation.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text('Meaning: ${res.nativeTranslation}'),
                  ],
                  if (res.grammarExplanation.isNotEmpty) ...[
                    const Divider(height: 20),
                    Text('Explanation:', style: theme.textTheme.labelMedium),
                    Text(res.grammarExplanation),
                  ],
                  if (res.exampleSentences.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text('Examples:', style: theme.textTheme.labelMedium),
                    ...res.exampleSentences.map((ex) => Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('• $ex'),
                        )),
                  ],
                  if (res.pronunciationTip.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Tip: ${res.pronunciationTip}',
                      style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _CommonMistakesTab extends StatelessWidget {
  final CorrectionController controller;
  const _CommonMistakesTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.commonMistakes.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('No recurring mistakes yet. Check sentences to build your list!'),
          ),
        );
      }
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: controller.commonMistakes.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = controller.commonMistakes[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(child: Text('${item.count}x')),
              title: Text(item.mistakeType, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Wrong: ${item.latestExample}\nRight: ${item.latestCorrection}'),
              isThreeLine: true,
            ),
          );
        },
      );
    });
  }
}

class _HistoryTab extends StatelessWidget {
  final CorrectionController controller;
  const _HistoryTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.history.isEmpty) {
        return const Center(child: Text('No correction history yet.'));
      }
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: controller.history.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final item = controller.history[index];
          return Card(
            child: ListTile(
              title: Text(item.correctedSentence, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('Original: ${item.originalSentence} (${item.mistakeType})'),
              trailing: IconButton(
                icon: const Icon(Icons.volume_up_outlined),
                onPressed: () => controller.voice.speak(item.correctedSentence),
              ),
            ),
          );
        },
      );
    });
  }
}
