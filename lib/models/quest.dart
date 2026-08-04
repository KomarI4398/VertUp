class Quest {
  final String id;
  final String titleRu;
  final String titleEn;
  final String descriptionRu;
  final String descriptionEn;
  final int xpReward;
  final bool isHardcore;
  final bool isCustom;

  const Quest({
    required this.id,
    required this.titleRu,
    required this.titleEn,
    required this.descriptionRu,
    required this.descriptionEn,
    required this.xpReward,
    required this.isHardcore,
    this.isCustom = false,
  });

  String getTitle(String lang) => lang == 'ru' ? titleRu : (titleEn.isNotEmpty ? titleEn : titleRu);
  String getDescription(String lang) => lang == 'ru' ? descriptionRu : (descriptionEn.isNotEmpty ? descriptionEn : descriptionRu);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titleRu': titleRu,
      'titleEn': titleEn,
      'descriptionRu': descriptionRu,
      'descriptionEn': descriptionEn,
      'xpReward': xpReward,
      'isHardcore': isHardcore,
      'isCustom': isCustom,
    };
  }

  factory Quest.fromJson(Map<String, dynamic> json) {
    return Quest(
      id: json['id'] as String? ?? '',
      titleRu: json['titleRu'] as String? ?? '',
      titleEn: json['titleEn'] as String? ?? json['titleRu'] as String? ?? '',
      descriptionRu: json['descriptionRu'] as String? ?? '',
      descriptionEn: json['descriptionEn'] as String? ?? json['descriptionRu'] as String? ?? '',
      xpReward: (json['xpReward'] as num?)?.toInt() ?? 20,
      isHardcore: json['isHardcore'] as bool? ?? false,
      isCustom: json['isCustom'] as bool? ?? false,
    );
  }
}
