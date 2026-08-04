import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quest.dart';

class AIService {
  final Random _random = Random();

  static const Map<String, String> categories = {
    'study': '📚 Учеба / Продуктивность',
    'skill': '🎯 Новый навык / Практика',
    'fitness': '💪 Спорт / Тренировки',
    'outdoor': '📍 Прогулки / На улице',
    'lifestyle': '🧹 Быт / Порядок в доме',
    'mind': '🧘 Менталка / Осознанность',
  };

  static const Map<String, String> categoriesEn = {
    'study': '📚 Study / Productivity',
    'skill': '🎯 New Skill / Practice',
    'fitness': '💪 Sports / Workouts',
    'outdoor': '📍 Walks / Outdoor',
    'lifestyle': '🧹 Home / Order',
    'mind': '🧘 Mindfulness / Mental',
  };

  // База шаблонов квестов на двух языках
  final Map<String, List<Map<String, dynamic>>> _questTemplates = {
    'study': [
      {
        'titleRu': 'Пакет данных: {subject}',
        'titleEn': 'Data Packet: {subjectEn}',
        'descRu': 'Загрузи в свой нейроинтерфейс новые знания: изучай {subject} в течение {time} минут без перерыва на голограммы.',
        'descEn': 'Download new knowledge into your neural interface: study {subjectEn} for {time} minutes without hologram distractions.',
        'baseXp': 25,
      },
      {
        'titleRu': 'Цифровой аудит: {subject}',
        'titleEn': 'Digital Audit: {subjectEn}',
        'descRu': 'Удали весь цифровой мусор. Разбери {count} старых вкладок, писем или файлов по теме: {subject}.',
        'descEn': 'Clean up digital clutter. Sort through {count} old tabs, emails, or files regarding: {subjectEn}.',
        'baseXp': 15,
      },
      {
        'titleRu': 'Синхронизация нейросети',
        'titleEn': 'Neural Network Sync',
        'descRu': 'Почитай профильную литературу или документацию по теме {subject} в течение {time} минут.',
        'descEn': 'Read specialized literature or documentation on {subjectEn} for {time} minutes.',
        'baseXp': 20,
      },
      {
        'titleRu': 'Прошивка памяти: Конспект',
        'titleEn': 'Memory Firmware: Notes',
        'descRu': 'Запиши ключевые тезисы, формулы или правила по теме {subject}. Нужно зафиксировать не менее {count} важных мыслей.',
        'descEn': 'Write down key points, formulas, or rules on {subjectEn}. Capture at least {count} important thoughts.',
        'baseXp': 30,
      },
    ],
    'skill': [
      {
        'titleRu': 'Декомпиляция: {skill}',
        'titleEn': 'Decompilation: {skillEn}',
        'descRu': 'Разберись в сложной концепции. Посмотри туториал или прочитай техническую статью про {skill} и законспектируй суть.',
        'descEn': 'Deconstruct a complex concept. Watch a tutorial or read a technical article on {skillEn} and write a summary.',
        'baseXp': 30,
      },
      {
        'titleRu': 'Прототипирование: {skill}',
        'titleEn': 'Prototyping: {skillEn}',
        'descRu': 'Практика в полевых условиях. Потрать {time} минут на создание простейшего проекта или упражнения, используя {skill}.',
        'descEn': 'Field practice. Spend {time} minutes creating a basic project or exercise using {skillEn}.',
        'baseXp': 40,
      },
      {
        'titleRu': 'Спидран-сессия: {skill}',
        'titleEn': 'Speedrun Session: {skillEn}',
        'descRu': 'Врубай максимальную концентрацию. В течение {time} минут непрерывно и без отвлечений практикуй {skill}.',
        'descEn': 'Activate maximum focus. Practice {skillEn} continuously for {time} minutes without distractions.',
        'baseXp': 35,
      },
    ],
    'fitness': [
      {
        'titleRu': 'Калибровка сервоприводов',
        'titleEn': 'Servomotor Calibration',
        'descRu': 'Твоему телу нужна био-оптимизация. Сделай {count} приседаний или выпадов для укрепления опорных систем ног.',
        'descEn': 'Your body needs bio-optimization. Perform {count} squats or lunges to strengthen leg support systems.',
        'baseXp': 20,
      },
      {
        'titleRu': 'Разгон процессора: Кардио',
        'titleEn': 'CPU Overclock: Cardio',
        'descRu': 'Выведи кардиосистему на пиковую мощность: выполни {time}-минутную интенсивную тренировку, берпи или пробежку.',
        'descEn': 'Push your cardio system to peak power: perform a {time}-minute intense workout, burpees, or jog.',
        'baseXp': 35,
      },
      {
        'titleRu': 'Защитный контур: Планка',
        'titleEn': 'Shield Contour: Plank',
        'descRu': 'Зафиксируй тело в статике. Продержись в планке {time} секунд. Не дай сервоприводам перегреться.',
        'descEn': 'Hold your body in static pose. Hold a plank for {time} seconds without overheating.',
        'baseXp': 25,
      },
    ],
    'outdoor': [
      {
        'titleRu': 'Разведка секторов',
        'titleEn': 'Sector Reconnaissance',
        'descRu': 'Выйди из своего жилого отсека на улицы города. Пройди пешком не менее {count} шагов.',
        'descEn': 'Step outside your residential module into the city. Walk at least {count} steps.',
        'baseXp': 25,
      },
      {
        'titleRu': 'Дроп-офф вслепую',
        'titleEn': 'Blind Drop-off',
        'descRu': 'Поменяй привычный маршрут. Дойди до точки назначения абсолютно новой дорогой, потратив не менее {time} минут.',
        'descEn': 'Change your routine route. Reach your destination via a completely new path, spending at least {time} minutes.',
        'baseXp': 30,
      },
    ],
    'lifestyle': [
      {
        'titleRu': 'Очистка матрицы: {place}',
        'titleEn': 'Matrix Purge: {placeEn}',
        'descRu': 'В твоем убежище критический уровень энтропии. Наведи идеальный порядок в зоне ({place}) за {time} минут.',
        'descEn': 'Entropy level critical in your shelter. Clean up area ({placeEn}) within {time} minutes.',
        'baseXp': 15,
      },
      {
        'titleRu': 'Дезинфекция терминала',
        'titleEn': 'Terminal Sanitization',
        'descRu': 'Протри влажными салфетками свои главные рабочие инструменты: клавиатуру, мышь, монитор и экран смартфона.',
        'descEn': 'Wipe down your primary work tools: keyboard, mouse, monitor, and smartphone screen.',
        'baseXp': 10,
      },
    ],
    'mind': [
      {
        'titleRu': 'Перезагрузка ядра (Медитация)',
        'titleEn': 'Core Reboot (Meditation)',
        'descRu': 'Очисти оперативную память от фонового стресса. Проведи {time} минут в полной тишине, концентрируясь только на дыхании.',
        'descEn': 'Clear RAM from background stress. Spend {time} minutes in complete silence focusing on breath.',
        'baseXp': 20,
      },
      {
        'titleRu': 'Защитный экран ЭМИ',
        'titleEn': 'EMP Shielding',
        'descRu': 'Устрой полный цифровой детокс. Проведи {time} минут без экранов смартфонов, мониторов и любых гаджетов.',
        'descEn': 'Conduct full digital detox. Spend {time} minutes away from smartphones, monitors, and all devices.',
        'baseXp': 30,
      },
    ],
  };

  final List<String> _subjectsRu = ['Программирование', 'Английский язык', 'Математика', 'UI/UX Дизайн', 'Финансы', 'Нейросети'];
  final List<String> _subjectsEn = ['Programming', 'English Language', 'Mathematics', 'UI/UX Design', 'Finance', 'Neural Networks'];

  final List<String> _skillsRu = ['Dart/Flutter', 'Figma', 'Монтаж видео', 'Рисование', '3D-моделирование'];
  final List<String> _skillsEn = ['Dart/Flutter', 'Figma', 'Video Editing', 'Drawing', '3D Modeling'];

  final List<String> _placesRu = ['рабочий стол', 'кухонный блок', 'гардероб', 'прихожая'];
  final List<String> _placesEn = ['desk', 'kitchen counter', 'wardrobe', 'hallway'];

  Future<int> getRemainingGenerationsToday() async {
    final prefs = await SharedPreferences.getInstance();
    final String todayStr = DateTime.now().toIso8601String().split('T')[0];
    final String lastDate = prefs.getString('last_generation_date') ?? '';
    if (lastDate != todayStr) return 2;
    final used = prefs.getInt('quests_generated_today') ?? 0;
    return max(0, 2 - used);
  }

  Future<Quest> generateQuest({
    required int userLevel,
    required String userTitle,
    required String selectedCategory,
    required List<String> excludedCategories,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final String todayStr = DateTime.now().toIso8601String().split('T')[0];
    
    final String lastGenerationDate = prefs.getString('last_generation_date') ?? '';
    int questsToday = prefs.getInt('quests_generated_today') ?? 0;

    if (lastGenerationDate == todayStr) {
      if (questsToday >= 2) {
        throw Exception("Дневной лимит генераций (2/2) исчерпан. Возвращайтесь завтра!");
      }
    } else {
      questsToday = 0;
    }

    await Future.delayed(const Duration(milliseconds: 300));

    String finalCategory = selectedCategory;
    if (selectedCategory == 'random') {
      final availableCategories = categories.keys
          .where((cat) => !excludedCategories.contains(cat))
          .toList();
      
      if (availableCategories.isEmpty) {
        finalCategory = 'study';
      } else {
        finalCategory = availableCategories[_random.nextInt(availableCategories.length)];
      }
    }

    final templates = _questTemplates[finalCategory] ?? _questTemplates['study']!;
    final template = templates[_random.nextInt(templates.length)];

    final int minutes = (5 + _random.nextInt(5) * 5) + (userLevel * 2); 
    final int repeats = (10 + _random.nextInt(4) * 5) + (userLevel * 3); 
    final int smallCounts = 3 + _random.nextInt(4);

    final int idxSubject = _random.nextInt(_subjectsRu.length);
    final String subjectRu = _subjectsRu[idxSubject];
    final String subjectEn = _subjectsEn[idxSubject];

    final int idxSkill = _random.nextInt(_skillsRu.length);
    final String skillRu = _skillsRu[idxSkill];
    final String skillEn = _skillsEn[idxSkill];

    final int idxPlace = _random.nextInt(_placesRu.length);
    final String placeRu = _placesRu[idxPlace];
    final String placeEn = _placesEn[idxPlace];

    String titleRu = template['titleRu'] as String;
    String titleEn = template['titleEn'] as String;
    String descRu = template['descRu'] as String;
    String descEn = template['descEn'] as String;

    final int baseXp = template['baseXp'] as int;
    final String countStr = (baseXp < 20 ? smallCounts : repeats).toString();

    titleRu = titleRu
        .replaceAll('{subject}', subjectRu)
        .replaceAll('{skill}', skillRu)
        .replaceAll('{place}', placeRu);

    titleEn = titleEn
        .replaceAll('{subjectEn}', subjectEn)
        .replaceAll('{skillEn}', skillEn)
        .replaceAll('{placeEn}', placeEn);

    descRu = descRu
        .replaceAll('{subject}', subjectRu)
        .replaceAll('{skill}', skillRu)
        .replaceAll('{place}', placeRu)
        .replaceAll('{time}', minutes.toString())
        .replaceAll('{count}', countStr);

    descEn = descEn
        .replaceAll('{subjectEn}', subjectEn)
        .replaceAll('{skillEn}', skillEn)
        .replaceAll('{placeEn}', placeEn)
        .replaceAll('{time}', minutes.toString())
        .replaceAll('{count}', countStr);

    if (userLevel > 3) {
      titleRu = '[$userTitle] $titleRu';
      titleEn = '[$userTitle] $titleEn';
    }

    final int finalXp = baseXp + (userLevel * 2) + _random.nextInt(8);

    questsToday++;
    await prefs.setString('last_generation_date', todayStr);
    await prefs.setInt('quests_generated_today', questsToday);

    return Quest(
      id: 'gen_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(1000)}',
      titleRu: titleRu,
      titleEn: titleEn,
      descriptionRu: descRu,
      descriptionEn: descEn,
      xpReward: finalXp,
      isHardcore: finalXp > 45,
      isCustom: true,
    );
  }
}
