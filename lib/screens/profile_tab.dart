import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/quest_controller.dart';
import '../providers/settings_provider.dart';
import 'home_screen.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $urlString');
    }
  }

  void _showAvatarPicker(BuildContext context, QuestController controller) {
    final List<String> availableAvatars = [
      '🥷', '👾', '🤖', '🦊', '🐯', '🦸', '🐱', '🐺', 
      '🧙', '🧛', '👹', '👽', '💀', '🤡', '🐼', '🚀'
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardTheme.color,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Выбери аватар',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 20),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                ),
                itemCount: availableAvatars.length,
                itemBuilder: (context, index) {
                  final avatar = availableAvatars[index];
                  final isSelected = controller.avatarAsset == avatar;

                  return GestureDetector(
                    onTap: () {
                      controller.updateProfile(
                        newName: controller.username,
                        newAvatar: avatar,
                        newTitle: controller.profileTitle,
                      );
                      Navigator.pop(context);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected 
                            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.2) 
                            : Colors.black12,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected 
                              ? Theme.of(context).colorScheme.primary 
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          avatar,
                          style: const TextStyle(fontSize: 32),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _showLogoutDialog(BuildContext context, SettingsProvider settings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardTheme.color,
        title: Text(settings.translate('Выход из аккаунта', 'Sign Out')),
        content: Text(settings.translate('Вы действительно хотите выйти?', 'Are you sure you want to sign out?')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(settings.translate('Отмена', 'Cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              Navigator.pop(context);
              await FirebaseAuth.instance.signOut();
            },
            child: Text(settings.translate('Выйти', 'Sign Out'), style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  String _getThemeDisplayName(String themeKey, String lang) {
    switch (themeKey) {
      case 'dark_cyber':
        return lang == 'ru' ? '🟢 Киберпанк' : '🟢 Cyber Green';
      case 'dark_sunset':
        return lang == 'ru' ? '🌅 Закат' : '🌅 Dark Sunset';
      case 'dark_chocolate':
        return lang == 'ru' ? '☕ Шоколад' : '☕ Dark Chocolate';
      case 'dark_neon':
        return lang == 'ru' ? '⚡ Неон' : '⚡ Dark Neon';
      default:
        return themeKey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final controller = context.watch<QuestController>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => _showAvatarPicker(context, controller),
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                AvatarWidget(asset: controller.avatarAsset, radius: 46, fontSize: 44),
                CircleAvatar(
                  radius: 14,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: const Icon(Icons.edit_rounded, size: 14, color: Colors.black),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(controller.username, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              controller.profileTitle,
              style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
          
          const SizedBox(height: 20),

          // Карточка статистики
          Card(
            color: Theme.of(context).cardTheme.color,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text('${controller.level}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                      const SizedBox(height: 2),
                      Text(settings.translate('Уровень', 'Level'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                  Container(height: 30, width: 1, color: Colors.white12),
                  Column(
                    children: [
                      Text('${controller.xp}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
                      const SizedBox(height: 2),
                      Text(settings.translate('Всего XP', 'Total XP'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                  Container(height: 30, width: 1, color: Colors.white12),
                  Column(
                    children: [
                      Text('🔥 ${controller.streak}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.orangeAccent)),
                      const SizedBox(height: 2),
                      Text(settings.translate('Стрик', 'Streak'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const Divider(height: 36, color: Colors.white12),
          
          // НАСТРОЙКИ ИНТЕРФЕЙСА
          ListTile(
            leading: const Icon(Icons.translate_rounded),
            title: Text(settings.translate('Язык / Language', 'Language / Язык')),
            trailing: Text(
              settings.currentLanguage.toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white70),
            ),
            onTap: () {
              final nextLang = settings.currentLanguage == 'ru' ? 'en' : 'ru';
              settings.setLanguage(nextLang);
            },
          ),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: Text(settings.translate('Тема оформления', 'App Theme')),
            trailing: Text(
              _getThemeDisplayName(settings.currentTheme, settings.currentLanguage),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            onTap: () {
              final themes = ['dark_cyber', 'dark_sunset', 'dark_chocolate', 'dark_neon'];
              final currentIndex = themes.indexOf(settings.currentTheme);
              final nextIndex = (currentIndex + 1) % themes.length;
              settings.setTheme(themes[nextIndex]);
            },
          ),
          
          const Divider(height: 36, color: Colors.white12),
          
          // БЛОК "О ПРИЛОЖЕНИИ"
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                settings.translate('О приложении', 'About App'),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                settings.translate(
                  'VertUp — это интерактивный трекер для геймификации реальной жизни. Выполняйте ежедневные квесты, генерируйте новые через ИИ, прокачивайте уровень и соревнуйтесь в синдикате.',
                  'VertUp is an interactive tracker for gamifying real life. Complete daily quests, craft AI challenges, level up, and compete in team syndicates.',
                ),
                style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.code_rounded),
            title: Text(settings.translate('Разработчик', 'Developer')),
            subtitle: const Text('KomarI4398'),
            trailing: const Icon(Icons.open_in_new_rounded, size: 18),
            onTap: () => _launchURL('https://github.com/KomarI4398'),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: Text(settings.translate('Версия', 'Version')),
            trailing: const Text('2.1.0', style: TextStyle(color: Colors.white30)),
          ),

          if (controller.isOnline) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _showLogoutDialog(context, settings),
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: Text(settings.translate('Выйти из аккаунта', 'Sign Out')),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
