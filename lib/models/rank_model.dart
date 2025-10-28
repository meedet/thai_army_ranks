

class RankModel {
  final int? id;
  final String category;
  final String rankName;
  final String? rankNameShort;
  final String? description;
  final String? imgPath;
  final int rankIndex;

  // Static maps สำหรับใช้งานง่าย
  static const Map<String, String> categoryNames = {
    'army': 'ทหารบก',
    'navy': 'ทหารเรือ',
    'air_force': 'ทหารอากาศ',
  };

  const RankModel({
    this.id,
    required this.category,
    required this.rankName,
    this.rankNameShort,
    this.description,
    this.imgPath,
    required this.rankIndex,
  });

  // Helper methods
  String get categoryDisplayName => categoryNames[category] ?? category;
  String get categoryLogoPath => categoryLogos[category] ?? '';

  // Convert to Map for database operations
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'rank_name': rankName,
      'rank_name_short': rankNameShort,
      'description': description,
      'img_path': imgPath,
      'rank_index': rankIndex,
    };
  }

  // Create from Map (database result)
  factory RankModel.fromMap(Map<String, dynamic> map) {
    return RankModel(
      id: map['id'],
      category: map['category'],
      rankName: map['rank_name'],
      rankNameShort: map['rank_name_short'],
      description: map['description'],
      imgPath: map['img_path'],
      rankIndex: map['rank_index'],
    );
  }

  // Create from JSON (initial data)
  factory RankModel.fromJson(Map<String, dynamic> json) {
    return RankModel(
      category: json['category'],
      rankName: json['rank_name'],
      rankNameShort: json['rank_name_short'],
      description: json['description'],
      imgPath: json['img_path'],
      rankIndex: json['rank_index'],
    );
  }

  // Copy with modifications
  RankModel copyWith({
    int? id,
    String? category,
    String? rankName,
    String? rankNameShort,
    String? description,
    String? imgPath,
    int? rankIndex,
  }) {
    return RankModel(
      id: id ?? this.id,
      category: category ?? this.category,
      rankName: rankName ?? this.rankName,
      rankNameShort: rankNameShort ?? this.rankNameShort,
      description: description ?? this.description,
      imgPath: imgPath ?? this.imgPath,
      rankIndex: rankIndex ?? this.rankIndex,
    );
  }

  @override
  String toString() {
    return 'RankModel{id: $id, category: $category, rankName: $rankName, rankNameShort: $rankNameShort, description: $description, imgPath: $imgPath, rankIndex: $rankIndex}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RankModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

const Map<String, String> categoryNames = {
  'army': 'ทหารบก',
  'navy': 'ทหารเรือ',
  'air_force': 'ทหารอากาศ',
};

const Map<String, String> categoryLogos = {
  'army': 'assets/images/army_logo.png',
  'navy': 'assets/images/navy_logo.png',
  'air_force': 'assets/images/air_force_logo.png',
};