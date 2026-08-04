import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quest_controller.dart';
import '../providers/settings_provider.dart';

class QuestTab extends StatelessWidget {
  const QuestTab({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final controller = context.watch<QuestController>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.3)),
                ),
                child: Icon(Icons.style_rounded, color: Theme.of(context).colorScheme.primary, size: 26),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('VertUp', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
                    Text('Level up your real life', style: TextStyle(color: Colors.white54, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color, 
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '🔥 ${settings.translate('Серия: ', 'Streak: ')}${controller.streak}', 
                      style: const TextStyle(fontSize: 17, color: Colors.orangeAccent, fontWeight: FontWeight.bold)
                    ),
                    const Spacer(),
                    Text(
                      '⭐ ${settings.translate('Уровень: ', 'Lvl: ')}${controller.level}', 
                      style: const TextStyle(fontSize: 17, color: Colors.blueAccent, fontWeight: FontWeight.bold)
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: LinearProgressIndicator(
                    value: controller.levelProgress, 
                    minHeight: 10,
                    backgroundColor: Colors.white10,
                    valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.primary),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${controller.xpIntoLevel}/100 XP ${settings.translate('до уровня', 'to next level')} ${controller.level + 1}', 
                  style: const TextStyle(color: Colors.white54, fontSize: 12)
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            switchInCurve: Curves.easeOutBack,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (Widget child, Animation<double> animation) {
              return ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              );
            },
            child: controller.questRevealed 
                ? const _QuestFace(key: ValueKey('Face')) 
                : const _QuestBack(key: ValueKey('Back')),
          ),
          
          const SizedBox(height: 20),
          const _QuestActions(),
          
          if (controller.customQuests.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              settings.translate('📜 Принятые контракты', '📜 Accepted Contracts'),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white70),
            ),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.customQuests.length,
              itemBuilder: (context, index) {
                final customQuest = controller.customQuests[index];
                final isCurrent = customQuest.id == controller.todayNormalQuest.id;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: isCurrent 
                        ? Theme.of(context).colorScheme.primary.withOpacity(0.1) 
                        : Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isCurrent ? Theme.of(context).colorScheme.primary.withOpacity(0.5) : Colors.white10,
                    ),
                  ),
                  child: ListTile(
                    title: Text(
                      customQuest.getTitle(settings.currentLanguage),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isCurrent ? Theme.of(context).colorScheme.primary : Colors.white,
                      ),
                    ),
                    subtitle: Text(
                      customQuest.getDescription(settings.currentLanguage),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: Colors.white54),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.greenAccent.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '+${customQuest.xpReward} XP',
                            style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 11),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.white38),
                          onPressed: () => controller.deleteCustomQuest(customQuest.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],

          const SizedBox(height: 24),
          Text(
            settings.translate('Приложение верит в вашу честность... 🎭', 'The app believes in your honesty... 🎭'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Colors.white30, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}

class _QuestBack extends StatelessWidget {
  const _QuestBack({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final controller = context.watch<QuestController>();

    return Container(
      padding: const EdgeInsets.all(24),
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary.withOpacity(0.15),
            Theme.of(context).cardTheme.color!,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.3)),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_open_rounded, size: 48, color: Theme.of(context).colorScheme.primary.withOpacity(0.7)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: controller.revealQuest,
              icon: const Icon(Icons.visibility_rounded),
              label: Text(
                settings.translate('Открыть квест', 'Reveal Quest'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestFace extends StatelessWidget {
  const _QuestFace({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final controller = context.watch<QuestController>();
    final quest = controller.currentQuest;

    return Container(
      padding: const EdgeInsets.all(24),
      constraints: const BoxConstraints(minHeight: 220),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color, 
        borderRadius: BorderRadius.circular(24), 
        border: Border.all(
          color: quest.isHardcore ? Colors.redAccent.withOpacity(0.6) : Theme.of(context).colorScheme.primary.withOpacity(0.4),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    quest.isHardcore ? Icons.bolt_rounded : Icons.star_rounded, 
                    color: quest.isHardcore ? Colors.redAccent : Theme.of(context).colorScheme.primary
                  ),
                  const SizedBox(width: 8),
                  Text(
                    quest.isHardcore 
                        ? settings.translate('🔥 ХАРДКОР КВЕСТ', '🔥 HARDCORE QUEST') 
                        : settings.translate('🎲 КВЕСТ ДНЯ', '🎲 QUEST OF THE DAY'),
                    style: TextStyle(
                      fontWeight: FontWeight.bold, 
                      fontSize: 13,
                      color: quest.isHardcore ? Colors.redAccent : Theme.of(context).colorScheme.primary
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.greenAccent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '+${quest.xpReward} XP',
                  style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(quest.getTitle(settings.currentLanguage), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Text(quest.getDescription(settings.currentLanguage), style: const TextStyle(fontSize: 15, color: Colors.white70, height: 1.3)),
        ],
      ),
    );
  }
}

class _QuestActions extends StatelessWidget {
  const _QuestActions();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final controller = context.watch<QuestController>();

    if (!controller.questRevealed) return const SizedBox();

    if (controller.questCompleted) {
      return Card(
        color: Colors.green.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Colors.greenAccent, width: 1.5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                '🎉 ${settings.translate('Выполнено: ', 'Completed: ')} "${controller.getCompletedText(settings.currentLanguage)}"',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.greenAccent, fontSize: 15),
              ),
              const SizedBox(height: 4),
              Text(
                settings.translate('Возвращайтесь завтра за новым квестом!', 'Come back tomorrow for a new quest!'),
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.greenAccent,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: controller.completeQuest,
          icon: const Icon(Icons.check_circle_rounded),
          label: Text(
            settings.translate('ВЫПОЛНЕНО', 'COMPLETE'),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: controller.panicUsed ? Colors.white38 : Colors.redAccent,
            side: BorderSide(color: controller.panicUsed ? Colors.white12 : Colors.redAccent),
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: controller.panicUsed ? null : controller.usePanicButton,
          icon: const Icon(Icons.warning_amber_rounded, size: 18),
          label: Text(
            controller.panicUsed 
                ? settings.translate('Паника активирована', 'Panic Active') 
                : settings.translate('Мне слабо (Паника)', 'I Chicken Out (Panic)'),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
