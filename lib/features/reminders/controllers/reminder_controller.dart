import 'package:flutter/material.dart';
import '../../../data/repositories/reminder_repository.dart';
import '../../../core/models/reminder_model.dart';

class ReminderController extends ChangeNotifier {
  final ReminderRepository _repository = ReminderRepository();
  
  List<ReminderModel> _reminders = [];
  List<ReminderModel> _upcomingReminders = [];
  List<ReminderModel> _overdueReminders = [];

  List<ReminderModel> get reminders => _reminders;
  List<ReminderModel> get upcomingReminders => _upcomingReminders;
  List<ReminderModel> get overdueReminders => _overdueReminders;

  ReminderController() {
    loadReminders();
  }

  Future<void> loadReminders() async {
    _reminders = await _repository.getReminders();
    _upcomingReminders = await _repository.getUpcomingReminders();
    _overdueReminders = await _repository.getOverdueReminders();
    notifyListeners();
  }

  Future<void> addReminder(Map<String, dynamic> reminderData) async {
    final reminder = ReminderModel(
      id: reminderData['id'],
      title: reminderData['title'],
      description: reminderData['description'],
      dateTime: DateTime.parse(reminderData['dateTime']),
      repeatType: reminderData['repeatType'] ?? 'none',
      isVoice: reminderData['isVoice'] ?? true,
      location: reminderData['location'],
      createdAt: DateTime.parse(reminderData['createdAt']),
    );

    await _repository.addReminder(reminder);
    await loadReminders();
  }

  Future<void> deleteReminder(String id) async {
    await _repository.deleteReminder(id);
    await loadReminders();
  }

  Future<void> markAsCompleted(String id) async {
    await _repository.markAsCompleted(id);
    await loadReminders();
  }

  Future<void> checkReminders() async {
    await loadReminders();
    // Check for reminders that need to be triggered
    for (var reminder in _reminders) {
      if (!reminder.isCompleted && 
          reminder.dateTime.isBefore(DateTime.now())) {
        // Reminder is due
        // Will be handled by notification service
      }
    }
  }
}