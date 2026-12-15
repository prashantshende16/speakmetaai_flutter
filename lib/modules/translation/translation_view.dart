import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'translation_controller.dart';

class TranslationView extends GetView<TranslationController> {
  const TranslationView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text('${controller.sourceLanguage.value} to English')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Obx(() {
            return Wrap(
              spacing: 10,
              children: ['Marathi', 'Hindi'].map((lang) {
                return ChoiceChip(
                  label: Text(lang == 'Marathi' ? 'Marathi (मराठी)' : 'Hindi (हिन्दी)'),
                  selected: controller.sourceLanguage.value == lang,
                  onSelected: (_) => controller.sourceLanguage.value = lang,
                );
              }).toList(),
            );
          }),
          const SizedBox(height: 12),
          Obx(() {
            final hint = controller.sourceLanguage.value == 'Marathi'
                ? 'उदा. मला इंग्रजी शिकायचे आहे.'
                : 'उदा. मुझे अंग्रेजी सीखनी है।';
            return TextField(
              controller: controller.textController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Speak or type in ${controller.sourceLanguage.value}',
                hintText: hint,
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.voice.isListening.value ? Icons.stop_circle : Icons.mic,
                  ),
                  color: controller.voice.isListening.value
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                  onPressed: controller.toggleMic,
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          Obx(() {
            return FilledButton.icon(
              onPressed: controller.isTranslating.value ? null : controller.translate,
              icon: controller.isTranslating.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.translate_rounded),
              label: Text(
                controller.isTranslating.value ? 'Translating...' : 'Translate to Natural English',
              ),
            );
          }),
          const SizedBox(height: 16),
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

            final res = controller.result.value;
            if (res == null) return const SizedBox.shrink();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  color: theme.colorScheme.primaryContainer.withValues(alpha: 0.4),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Natural English', style: theme.textTheme.labelLarge),
                            Row(
                              children: [
                                IconButton(
                                  tooltip: 'Listen',
                                  icon: const Icon(Icons.volume_up_rounded),
                                  onPressed: () => controller.voice.speak(res.naturalEnglish),
                                ),
                                IconButton(
                                  tooltip: 'Save Favourite',
                                  icon: Icon(
                                    controller.isSavedFavourite.value
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: controller.isSavedFavourite.value ? Colors.red : null,
                                  ),
                                  onPressed: controller.saveToFavourites,
                                ),
                              ],
                            ),
                          ],
                        ),
                        Text(
                          res.naturalEnglish,
                          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        if (res.sentenceStructureTip.isNotEmpty) ...[
                          const Divider(height: 20),
                          Text('Sentence Structure:', style: theme.textTheme.labelMedium),
                          const SizedBox(height: 4),
                          Text(res.sentenceStructureTip),
                        ],
                      ],
                    ),
                  ),
                ),
                if (res.wordByWord.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text('Word-by-Word Meaning', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: res.wordByWord
                        .map((w) => Chip(label: Text('${w.source} -> ${w.english}')))
                        .toList(),
                  ),
                ],
                if (res.similarSentences.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text('Similar Practice Sentences', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 6),
                  ...res.similarSentences.map((s) => Card(
                        child: ListTile(
                          title: Text(s.english, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(s.native),
                          trailing: IconButton(
                            icon: const Icon(Icons.volume_up_outlined),
                            onPressed: () => controller.voice.speak(s.english),
                          ),
                        ),
                      )),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }
}
