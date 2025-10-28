class ProfileModel {
  final int id;
  final String name;
  final int? rankId;
  final int? age;
  final String? code;

  const ProfileModel({
    this.id = 1, 
    required this.name,
    this.rankId,
    this.age,
    this.code,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'rank_id': rankId,
      'age': age,
      'code': code,
    };
  }

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      id: map['id'],
      name: map['name'],
      rankId: map['rank_id'],
      age: map['age'],
      code: map['code'],
    );
  }

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      name: json['name'],
      rankId: json['rank_id'],
      age: json['age'],
      code: json['code'],
    );
  }

  ProfileModel copyWith({
    int? id,
    String? name,
    int? rankId,
    int? age,
    String? code,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      name: name ?? this.name,
      rankId: rankId ?? this.rankId,
      age: age ?? this.age,
      code: code ?? this.code,
    );
  }


}
