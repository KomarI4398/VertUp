import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quest_controller.dart';
import '../providers/settings_provider.dart';
import '../services/ai_service.dart';
import '../models/quest.dart';

class CreateQuestTab extends StatefulWidget {
  const CreateQuestTab({super.key});

  @override
  State<CreateQuestTab> createState() => _CreateQuestTabState();
}

class _CreateQuestTabState extends State<CreateQuestTab> {
  final AIService _aiService = AIService();
  
  String _selectedCategory = 'random'; 
  final List<String> _excludedCategories = []; 
  
  bool _isGenerating = false;
  Quest? _generatedQuest;
  int _remainingGenerations = 2;

  @override
  void initState() {
    super.initState();
    _loadRemainingGenerations();
  }

  Future<void> _loadRemainingGenerations() async {
    final remaining = await _aiService.getRemainingGenerationsToday();
    if (mounted) {
      setState(() => _remainingGenerations = remaining);
    }
  }

  void _startGeneration() async {
    final controller = context.read<QuestController>();
    final settings = context.read<SettingsProvider>();

    setState(() {
      _isGenerating = true;
      _generatedQuest = null;
    });

    try {
      final quest = await _aiService.generateQuest(
        userLevel: controller.level, 
        userTitle: controller.profileTitle,
        selectedCategory: _selectedCategory,
        excludedCategories: _excludedCategories,
      );
      
      await _loadRemainingGenerations();
      if (mounted) {
        setState(() => _generatedQuest = quest);
      }
    } catch (e) {
      final cleanErrorMessage = e.toString().replaceAll('Exception: ', '');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(cleanErrorMessage),
            duration: const Duration(seconds: 4),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final controller = context.watch<QuestController>();
    final categoriesMap = settings.currentLanguage == 'ru' 
        ? AIService.categories 
        : AIService.categoriesEn;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                settings.translate('ГЕНЕРАЦИЯ КВЕСТОВ', 'QUEST CRAFTING'),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.2),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _remainingGenerations > 0 
                      ? Theme.of(context).colorScheme.primary.withOpacity(0.15)
                      : Colors.redAccent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _remainingGenerations > 0 
                        ? Theme.of(context).colorScheme.primary
                        : Colors.redAccent,
                  ),
                ),
                child: Text(
                  '${settings.translate('Лимит', 'Limit')}: $_remainingGenerations/2',
                  style: TextStyle(
                    fontSize: 12, 
                    fontWeight: FontWeight.bold,
                    color: _remainingGenerations > 0 ? Theme.of(context).colorScheme.primary : Colors.redAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Card(
            color: Theme.of(context).cardTheme.color,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    settings.translate('Выбери вектор прокачки:', 'Choose upgrade vector:'), 
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 12),
                  ChoiceChip(
                    label: Text(settings.translate('🎲 Полный Рандом', '🎲 Full Random')),
                    selected: _selectedCategory == 'random',
                    onSelected: (val) => setState(() => _selectedCategory = 'random'),
                  ),
                  const SizedBox(height: 10),
                  const Divider(color: Colors.white12),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: categoriesMap.entries.map((entry) {
                      return ChoiceChip(
                        label: Text(entry.value),
                        selected: _selectedCategory == entry.key,
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = selected ? entry.key : 'random';
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          if (_selectedCategory == 'random')
            Card(
              color: Colors.red.withOpacity(0.04),
              shape: RoundedRectangleBorder(
                side: BorderSide(color: Colors.redAccent.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      settings.translate('🚫 Исключить из рандома:', '🚫 Exclude from random:'), 
                      style: const TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: categoriesMap.entries.map((entry) {
                        final isExcluded = _excludedCategories.contains(entry.key);
                        return FilterChip(
                          label: Text(
                            entry.value, 
                            style: TextStyle(
                              fontSize: 12, 
                              color: isExcluded ? Colors.redAccent : Colors.white70,
                            ),
                          ),
                          selected: isExcluded,
                          selectedColor: Colors.red.withOpacity(0.2),
                          checkmarkColor: Colors.redAccent,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _excludedCategories.add(entry.key);
                              } else {
                                _excludedCategories.remove(entry.key);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: (_isGenerating || _remainingGenerations <= 0) ? null : _startGeneration,
              icon: _isGenerating 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                  : const Icon(Icons.bolt_rounded),
              label: Text(
                _isGenerating 
                    ? settings.translate('Сборка матрицы...', 'Crafting matrix...') 
                    : settings.translate('СГЕНЕРИРОВАТЬ КВЕСТ', 'CRAFT QUEST'),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          const SizedBox(height: 28),

          if (_generatedQuest != null) ...[
            Text(
              settings.translate('✨ СГЕНЕРИРОВАННЫЙ КВЕСТ:', '✨ CRAFTED QUEST:'), 
              style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 12),
            Card(
              color: Colors.green.withOpacity(0.06),
              shape: RoundedRectangleBorder(
                side: BorderSide(color: Colors.greenAccent.withOpacity(0.4)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _generatedQuest!.getTitle(settings.currentLanguage), 
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.greenAccent.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '+${_generatedQuest!.xpReward} XP', 
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.greenAccent),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _generatedQuest!.getDescription(settings.currentLanguage), 
                      style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.3),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.greenAccent,
                  side: const BorderSide(color: Colors.greenAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  controller.addCustomQuestFromQuest(_generatedQuest!);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(settings.translate('Контракт принят и добавлен в ваш дневник!', 'Contract accepted and added to log!')),
                      backgroundColor: Colors.green,
                    ),
                  );
                  setState(() => _generatedQuest = null);
                },
                icon: const Icon(Icons.add_task_rounded),
                label: Text(
                  settings.translate('ПРИНЯТЬ КОНТРАКТ', 'ACCEPT CONTRACT'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
