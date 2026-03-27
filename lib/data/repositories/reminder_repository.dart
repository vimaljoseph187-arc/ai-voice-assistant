import '../local/database_helper.dart';
import '../../core/models/reminder_model.dart';
import '../../core/services/notification_service.dart';

class ReminderRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final NotificationService _notificationService = NotificationService();

  Future<void> addReminder(ReminderModel reminder) async {
    await _dbHelper.insertReminder(reminder);
    
    // Schedule notification
    if (reminder.dateTime.isAfter(DateTime.now())) {
      await _notificationService.showReminder(
        title: reminder.title,
        body: reminder.description,
        scheduledTime: reminder.dateTime,
        speakAloud: reminder.isVoice,
      );
    }
  }

  Future<List<ReminderModel>> getReminders({bool onlyActive = true}) async {
    return await _dbHelper.getReminders(onlyActive: onlyActive);
  }

  Future<ReminderModel?> getReminder(String id) async {
    return await _dbHelper.getReminder(id);
  }

  Future<void> updateReminder(ReminderModel reminder) async {
    await _dbHelper.updateReminder(reminder);
  }

  Future<void> deleteReminder(String id) async {
    await _dbHelper.deleteReminder(id);
  }

  Future<void> markAsCompleted(String id) async {
    final reminder = await getReminder(id);
    if (reminder != null) {
      final updated = ReminderModel(
        id: reminder.id,
        title: reminder.title,
        description: reminder.description,
        dateTime: reminder.dateTime,
        repeatType: reminder.repeatType,
        isVoice: reminder.isVoice,
        location: reminder.location,
        createdAt: reminder.createdAt,
        isCompleted: true,
        completedAt: DateTime.now(),
        createdBy: reminder.createdBy,
      );
      await updateReminder(updated);
    }
  }

  Future<List<ReminderModel>> getUpcomingReminders() async {
    final all = await getReminders(onlyActive: true);
    return all.where((r) => r.dateTime.isAfter(DateTime.now())).toList();
  }

  Future<List<ReminderModel>> getOverdueReminders() async {
    final all = await getReminders(onlyActive: true);
    return all.where((r) => r.dateTime.isBefore(DateTime.now())).toList();
  }

  Future<List<ReminderModel>> getTodayReminders() async {
    final all = await getReminders(onlyActive: true);
    final today = DateTime.now();
    return all.where((r) =>
      r.dateTime.year == today.year &&
      r.dateTime.month == today.month &&
      r.dateTime.day == today.day
    ).toList();
  }
}