class ReminderModel {
  final String id;
  final String title;
  final String description;
  final DateTime dateTime;
  final String repeatType;
  final bool isVoice;
  final String? location;
  final DateTime createdAt;
  final bool isCompleted;
  final DateTime? completedAt;
  final String? createdBy;

  ReminderModel({
    required this.id,
    required this.title,
    required this.description,
    required this.dateTime,
    this.repeatType = 'none',
    this.isVoice = true,
    this.location,
    required this.createdAt,
    this.isCompleted = false,
    this.completedAt,
    this.createdBy,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'dateTime': dateTime.toIso8601String(),
    'repeatType': repeatType,
    'isVoice': isVoice,
    'location': location,
    'createdAt': createdAt.toIso8601String(),
    'isCompleted': isCompleted,
    'completedAt': completedAt?.toIso8601String(),
    'createdBy': createdBy,
  };

  factory ReminderModel.fromJson(Map<String, dynamic> json) => ReminderModel(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    dateTime: DateTime.parse(json['dateTime']),
    repeatType: json['repeatType'] ?? 'none',
    isVoice: json['isVoice'] ?? true,
    location: json['location'],
    createdAt: DateTime.parse(json['createdAt']),
    isCompleted: json['isCompleted'] ?? false,
    completedAt: json['completedAt'] != null 
        ? DateTime.parse(json['completedAt']) 
        : null,
    createdBy: json['createdBy'],
  );

  bool get isOverdue => dateTime.isBefore(DateTime.now()) && !isCompleted;

  String get formattedDateTime {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final reminderDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (reminderDate == today) {
      return 'Today at ${_formatTime(dateTime)}';
    } else if (reminderDate == tomorrow) {
      return 'Tomorrow at ${_formatTime(dateTime)}';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} at ${_formatTime(dateTime)}';
    }
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}