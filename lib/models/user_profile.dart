class UserProfile {
  final String uid;
  final String username;
  final String avatarAsset;
  final String title;
  final int xp;
  final int streak;

  UserProfile({
    required this.uid,
    required this.username,
    required this.avatarAsset,
    required this.title,
    required this.xp,
    required this.streak,
  });

  int get level => (xp ~/ 100) + 1;

  factory UserProfile.fromFirestore(Map<String, dynamic> data, String id) {
    return UserProfile(
      uid: id,
      username: data['username'] as String? ?? 'Игрок',
      avatarAsset: data['avatarAsset'] as String? ?? '🥷',
      title: data['title'] as String? ?? 'Новичок',
      xp: (data['xp'] as num?)?.toInt() ?? 0,
      streak: (data['streak'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'avatarAsset': avatarAsset,
      'title': title,
      'xp': xp,
      'streak': streak,
    };
  }
}
