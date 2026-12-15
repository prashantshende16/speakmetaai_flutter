import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'conversation_controller.dart';

class ConversationView extends GetView<ConversationController> {
  const ConversationView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Speaking Coach'),
        actions: [
          Obx(() {
            return TextButton.icon(
              onPressed: () {
                controller.mode.value =
                    controller.mode.value == 'voice' ? 'learning' : 'voice';
              },
              icon: Icon(
                controller.mode.value == 'learning'
                    ? Icons.school
                    : Icons.record_voice_over,
                size: 18,
              ),
              label: Text(
                controller.mode.value == 'learning' ? 'Learning' : 'Voice',
              ),
            );
          }),
          IconButton(
            tooltip: 'End Session',
            icon: const Icon(Icons.stop_circle_outlined),
            onPressed: controller.endSession,
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: Obx(() {
              final current = controller.selectedTopic.value;
              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                scrollDirection: Axis.horizontal,
                itemCount: controller.topics.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final topic = controller.topics[index];
                  return ChoiceChip(
                    label: Text(topic, style: const TextStyle(fontSize: 12)),
                    selected: current == topic,
                    onSelected: (_) {
                      controller.selectedTopic.value = topic;
                      controller.startSession();
                    },
                  );
                },
              );
            }),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isStarting.value) {
                return const Center(child: CircularProgressIndicator());
              }
              return ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  final msg = controller.messages[index];
                  return _ChatBubble(
                    entry: msg,
                    showLearningDetails: controller.mode.value == 'learning',
                    onSpeak: () => controller.voice.speak(msg.text),
                  );
                },
              );
            }),
          ),
          Obx(() {
            final err = controller.errorMessage.value ?? controller.voice.lastError.value;
            if (err == null) return const SizedBox.shrink();
            return Container(
              width: double.infinity,
              color: theme.colorScheme.errorContainer,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Text(
                err,
                style: TextStyle(color: theme.colorScheme.onErrorContainer, fontSize: 12),
              ),
            );
          }),
          _VoiceControlsBar(controller: controller),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final ChatEntry entry;
  final bool showLearningDetails;
  final VoidCallback onSpeak;

  const _ChatBubble({
    required this.entry,
    required this.showLearningDetails,
    required this.onSpeak,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final align = entry.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bgColor = entry.isUser
        ? theme.colorScheme.primaryContainer
        : theme.colorScheme.surfaceContainerHighest;

    return Column(
      crossAxisAlignment: align,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(14),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.84),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Expanded(
                    child: Text(
                      entry.text,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                  if (!entry.isUser)
                    IconButton(
                      icon: const Icon(Icons.volume_up_rounded, size: 20),
                      onPressed: onSpeak,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                ],
              ),
              if (showLearningDetails && entry.correctedSentence != null) ...[
                const Divider(height: 16),
                Text(
                  'Better English: ${entry.correctedSentence}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (showLearningDetails && entry.grammarExplanation != null) ...[
                const SizedBox(height: 4),
                Text(
                  entry.grammarExplanation!,
                  style: theme.textTheme.bodySmall,
                ),
              ],
              if (showLearningDetails && entry.nativeTranslation != null) ...[
                const SizedBox(height: 6),
                Text(
                  entry.nativeTranslation!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _VoiceControlsBar extends StatelessWidget {
  final ConversationController controller;
  const _VoiceControlsBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller.textController,
                    decoration: const InputDecoration(
                      hintText: 'Tap mic to speak or type here...',
                      isDense: true,
                    ),
                    onSubmitted: controller.sendMessage,
                  ),
                ),
                const SizedBox(width: 8),
                Obx(() {
                  return IconButton.filledTonal(
                    onPressed: controller.isSending.value
                        ? null
                        : () => controller.sendMessage(controller.textController.text),
                    icon: controller.isSending.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded),
                  );
                }),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton.outlined(
                  tooltip: 'Repeat AI',
                  onPressed: controller.repeatLastAiMessage,
                  icon: const Icon(Icons.replay_rounded),
                ),
                Obx(() {
                  final listening = controller.voice.isListening.value;
                  return FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          listening ? theme.colorScheme.error : theme.colorScheme.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    onPressed: controller.toggleMic,
                    icon: Icon(listening ? Icons.stop : Icons.mic_rounded),
                    label: Text(listening ? 'Stop & Send' : 'Tap to Speak'),
                  );
                }),
                Obx(() {
                  final speaking = controller.voice.isSpeaking.value;
                  return IconButton.outlined(
                    tooltip: speaking ? 'Stop AI Voice' : 'AI Silent',
                    onPressed: speaking ? controller.voice.stopSpeaking : null,
                    icon: Icon(speaking ? Icons.volume_off : Icons.volume_up_outlined),
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
