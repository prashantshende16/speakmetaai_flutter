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
            final route = controller.voice.audioRoute.value;
            final btConnected = controller.voice.isBluetoothConnected.value;
            final wiredConnected = controller.voice.isWiredHeadsetConnected.value;

            IconData icon;
            Color? iconColor;
            if (route == 'bluetooth' || (btConnected && route != 'speaker')) {
              icon = Icons.bluetooth_audio;
              iconColor = Colors.blue;
            } else if (wiredConnected) {
              icon = Icons.headphones;
              iconColor = theme.colorScheme.primary;
            } else if (route == 'phone') {
              icon = Icons.phone_in_talk;
            } else {
              icon = btConnected ? Icons.bluetooth_connected : Icons.volume_up_outlined;
              if (btConnected) iconColor = Colors.blue;
            }

            return IconButton(
              tooltip: 'Audio & Mic Source',
              icon: Icon(icon, color: iconColor),
              onPressed: () => _showAudioRouteSheet(context),
            );
          }),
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
                controller: controller.scrollController,
                padding: const EdgeInsets.all(14),
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  final msg = controller.messages[index];
                  return _ChatBubble(
                    entry: msg,
                    showLearningDetails: controller.mode.value == 'learning',
                    onSpeak: () => controller.voice.speak(msg.text),
                    onSpeakCorrection: msg.correctedSentence != null
                        ? () => controller.voice.speak(msg.correctedSentence!)
                        : null,
                  );
                },
              );
            }),
          ),
          Obx(() {
            final suggestions = controller.suggestedReplies;
            if (suggestions.isEmpty) return const SizedBox.shrink();
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
              color: theme.colorScheme.surfaceContainerLow,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'What you can say next (tap to use, hold/speaker to listen):',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: suggestions.map((reply) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InputChip(
                            avatar: const Icon(Icons.volume_up_outlined, size: 16),
                            label: Text(reply, style: const TextStyle(fontSize: 12)),
                            onPressed: () {
                              controller.textController.text = reply;
                              controller.voice.speak(reply);
                            },
                            onDeleted: () => controller.sendMessage(reply),
                            deleteIcon: const Icon(Icons.send_rounded, size: 16),
                            deleteButtonTooltipMessage: 'Send this reply',
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            );
          }),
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

  Future<void> _showAudioRouteSheet(BuildContext context) async {
    await controller.voice.refreshAudioStatus();
    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Obx(() {
            final current = controller.voice.audioRoute.value;
            final btConnected = controller.voice.isBluetoothConnected.value;
            final btName = controller.voice.bluetoothDeviceName.value;
            final wired = controller.voice.isWiredHeadsetConnected.value;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Audio & Microphone Source',
                      style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      btConnected
                          ? 'Bluetooth detected${btName.isNotEmpty ? ': $btName' : ''}'
                          : (wired ? 'Wired headset detected' : 'Using phone audio'),
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    leading: const Icon(Icons.volume_up_rounded),
                    title: const Text('Phone Speaker & Mic (Default)'),
                    subtitle: const Text('Best if Bluetooth mic sounds unclear'),
                    trailing: current == 'speaker'
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : null,
                    onTap: () async {
                      await controller.voice.setAudioRoute('speaker');
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.bluetooth_audio,
                      color: btConnected ? Colors.blue : Colors.grey,
                    ),
                    title: Text(
                      btName.isNotEmpty ? 'Bluetooth ($btName)' : 'Bluetooth Headset',
                    ),
                    subtitle: Text(
                      btConnected
                          ? 'Use Bluetooth mic & headphone audio'
                          : 'No Bluetooth headset connected',
                    ),
                    trailing: current == 'bluetooth'
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : null,
                    onTap: () async {
                      await controller.voice.setAudioRoute('bluetooth');
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  ),
                  ListTile(
                    leading: Icon(wired ? Icons.headphones : Icons.phone_in_talk),
                    title: Text(wired ? 'Wired Headset' : 'Phone Earpiece & Mic'),
                    subtitle: const Text('Private listening without loudspeaker'),
                    trailing: current == 'phone'
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : null,
                    onTap: () async {
                      await controller.voice.setAudioRoute('phone');
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final ChatEntry entry;
  final bool showLearningDetails;
  final VoidCallback onSpeak;
  final VoidCallback? onSpeakCorrection;

  const _ChatBubble({
    required this.entry,
    required this.showLearningDetails,
    required this.onSpeak,
    this.onSpeakCorrection,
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
              if (entry.correctedSentence != null || entry.grammarExplanation != null) ...[
                const Divider(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.amber.withValues(alpha: 0.45)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (entry.mistakeType != null && entry.mistakeType != 'None')
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            'Mistake: ${entry.mistakeType}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.orange.shade900,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      if (entry.correctedSentence != null)
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Say this instead: ${entry.correctedSentence}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.green.shade800,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.volume_up_outlined, size: 18),
                              onPressed: onSpeakCorrection ?? onSpeak,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      if (showLearningDetails && entry.grammarExplanation != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Why: ${entry.grammarExplanation!}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton.outlined(
                  tooltip: 'Repeat AI',
                  onPressed: controller.repeatLastAiMessage,
                  icon: const Icon(Icons.replay_rounded),
                ),
                Obx(() {
                  final listening = controller.voice.isListening.value;
                  final isAuto = controller.autoSend.value;
                  return FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          listening ? theme.colorScheme.error : theme.colorScheme.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    ),
                    onPressed: controller.toggleMic,
                    icon: Icon(listening ? Icons.stop : Icons.mic_rounded),
                    label: Text(
                      listening
                          ? (isAuto ? 'Stop & Send' : 'Stop')
                          : 'Tap to Speak',
                    ),
                  );
                }),
                Obx(() {
                  return FilterChip(
                    label: const Text('Auto', style: TextStyle(fontSize: 12)),
                    tooltip: 'Auto-send after 3s pause when ON; edit & send manually when OFF',
                    selected: controller.autoSend.value,
                    onSelected: (val) => controller.autoSend.value = val,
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
