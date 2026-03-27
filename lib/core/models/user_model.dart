class UserModel {
  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime lastActive;
  final Map<String, dynamic> preferences;
  final List<String> voiceSamples;
  final bool isActive;

  UserModel({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.lastActive,
    this.preferences = const {},
    this.voiceSamples = const [],
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'createdAt': createdAt.toIso8601String(),
    'lastActive': lastActive.toIso8601String(),
    'preferences': preferences,
    'voiceSamples': voiceSamples,
    'isActive': isActive,
  };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'],
    name: json['name'],
    createdAt: DateTime.parse(json['createdAt']),
    lastActive: DateTime.parse(json['lastActive']),
    preferences: Map<String, dynamic>.from(json['preferences'] ?? {}),
    voiceSamples: List<String>.from(json['voiceSamples'] ?? []),
    isActive: json['isActive'] ?? true,
  );
}