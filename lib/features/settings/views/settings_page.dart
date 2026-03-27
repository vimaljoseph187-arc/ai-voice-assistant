import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../controllers/settings_controller.dart';
import '../../../core/constants/app_constants.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.grey.shade800,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<SettingsController>(
        builder: (context, controller, child) {
          return ListView(
            children: [
              // Voice Settings Section
              _buildSection('Voice Settings', [
                _buildSwitchTile(
                  icon: Icons.power_settings_new,
                  title: 'Wake Word Detection',
                  subtitle: 'Enable "Hey Assistant" wake word',
                  value: controller.wakeWordEnabled,
                  onChanged: controller.toggleWakeWord,
                  color: Colors.blue,
                ),
                _buildSwitchTile(
                  icon: Icons.record_voice_over,
                  title: 'Voice Feedback',
                  subtitle: 'Hear responses spoken aloud',
                  value: controller.voiceFeedbackEnabled,
                  onChanged: controller.toggleVoiceFeedback,
                  color: Colors.green,
                ),
                _buildSliderTile(
                  icon: Icons.speed,
                  title: 'Speech Rate',
                  subtitle: 'Adjust how fast I speak',
                  value: controller.speechRate,
                  min: 0.3,
                  max: 1.0,
                  divisions: 7,
                  onChanged: controller.updateSpeechRate,
                  color: Colors.orange,
                ),
                _buildSliderTile(
                  icon: Icons.tune,
                  title: 'Voice Pitch',
                  subtitle: 'Adjust voice pitch',
                  value: controller.speechPitch,
                  min: 0.5,
                  max: 2.0,
                  divisions: 15,
                  onChanged: controller.updateSpeechPitch,
                  color: Colors.purple,
                ),
              ]),

              // Notification Settings
              _buildSection('Notifications', [
                _buildSwitchTile(
                  icon: Icons.notifications_active,
                  title: 'Reminder Notifications',
                  subtitle: 'Get notified for reminders',
                  value: controller.reminderNotifications,
                  onChanged: controller.toggleReminderNotifications,
                  color: Colors.orange,
                ),
                _buildSwitchTile(
                  icon: Icons.volume_up,
                  title: 'Voice Announcements',
                  subtitle: 'Announce reminders aloud',
                  value: controller.voiceAnnouncements,
                  onChanged: controller.toggleVoiceAnnouncements,
                  color: Colors.red,
                ),
                _buildListTile(
                  icon: Icons.notifications_off,
                  title: 'Quiet Hours',
                  subtitle: 'Set when not to disturb',
                  onTap: _showQuietHoursDialog,
                ),
              ]),

              // Privacy Settings
              _buildSection('Privacy', [
                _buildSwitchTile(
                  icon: Icons.location_on,
                  title: 'Location Services',
                  subtitle: 'Allow location access for reminders',
                  value: controller.locationEnabled,
                  onChanged: controller.toggleLocation,
                  color: Colors.green,
                ),
                _buildListTile(
                  icon: Icons.history,
                  title: 'Clear Conversation History',
                  subtitle: 'Delete all chat history',
                  onTap: _showClearHistoryDialog,
                ),
                _buildListTile(
                  icon: Icons.delete_forever,
                  title: 'Delete All Data',
                  subtitle: 'Remove all app data permanently',
                  onTap: _showDeleteDataDialog,
                  color: Colors.red,
                ),
              ]),

              // App Settings
              _buildSection('App Settings', [
                _buildListTile(
                  icon: Icons.language,
                  title: 'Language',
                  subtitle: 'English (US)',
                  onTap: () {},
                ),
                _buildListTile(
                  icon: Icons.brightness_medium,
                  title: 'Theme',
                  subtitle: 'System Default',
                  onTap: _showThemeDialog,
                ),
                _buildListTile(
                  icon: Icons.storage,
                  title: 'Storage Usage',
                  subtitle: 'Manage cached data',
                  onTap: _showStorageDialog,
                ),
              ]),

              // About Section
              _buildSection('About', [
                _buildListTile(
                  icon: Icons.info,
                  title: 'Version',
                  subtitle: '1.0.0',
                  onTap: () {},
                ),
                _buildListTile(
                  icon: Icons.code,
                  title: 'Open Source Licenses',
                  subtitle: 'View licenses',
                  onTap: _showLicenses,
                ),
                _buildListTile(
                  icon: Icons.feedback,
                  title: 'Send Feedback',
                  subtitle: 'Help us improve',
                  onTap: _showFeedbackDialog,
                ),
              ]),

              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
              letterSpacing: 1,
            ),
          ),
        ),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
    required Color color,
  }) {
    return SwitchListTile(
      secondary: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
      activeColor: color,
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (color ?? Colors.grey).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color ?? Colors.grey),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _buildSliderTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required Function(double) onChanged,
    required Color color,
  }) {
    return Column(
      children: [
        ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color),
          ),
          title: Text(title),
          subtitle: Text(subtitle),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(min.toStringAsFixed(1), style: const TextStyle(fontSize: 12)),
              Expanded(
                child: Slider(
                  value: value,
                  min: min,
                  max: max,
                  divisions: divisions,
                  onChanged: onChanged,
                  activeColor: color,
                ),
              ),
              Text(max.toStringAsFixed(1), style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }

  void _showQuietHoursDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quiet Hours'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Start Time'),
              subtitle: const Text('10:00 PM'),
              trailing: const Icon(Icons.edit),
              onTap: () {},
            ),
            ListTile(
              title: const Text('End Time'),
              subtitle: const Text('7:00 AM'),
              trailing: const Icon(Icons.edit),
              onTap: () {},
            ),
            SwitchListTile(
              title: const Text('Enable Quiet Hours'),
              value: false,
              onChanged: (value) {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile(
              title: const Text('Light'),
              value: 'light',
              groupValue: 'system',
              onChanged: (value) {},
            ),
            RadioListTile(
              title: const Text('Dark'),
              value: 'dark',
              groupValue: 'system',
              onChanged: (value) {},
            ),
            RadioListTile(
              title: const Text('System Default'),
              value: 'system',
              groupValue: 'system',
              onChanged: (value) {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _showStorageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Storage Usage'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(value: 0.3),
            const SizedBox(height: 8),
            const Text('30% used - 1.2 GB of 4 GB'),
            const SizedBox(height: 16),
            const ListTile(
              leading: Icon(Icons.chat),
              title: Text('Conversations'),
              trailing: Text('850 MB'),
            ),
            const ListTile(
              leading: Icon(Icons.mic),
              title: Text('Voice Samples'),
              trailing: Text('320 MB'),
            ),
            const ListTile(
              leading: Icon(Icons.cached),
              title: Text('Cache'),
              trailing: Text('50 MB'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Clear Cache'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showClearHistoryDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Conversation History'),
        content: const Text('Are you sure you want to delete all conversation history? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<SettingsController>().clearHistory();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('History cleared')),
              );
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showDeleteDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete All Data'),
        content: const Text('This will delete all your reminders, conversations, and settings. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<SettingsController>().deleteAllData();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('All data deleted')),
              );
            },
            child: const Text('Delete All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showFeedbackDialog() {
    final feedbackController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Feedback'),
        content: TextField(
          controller: feedbackController,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Tell us what you think...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Thank you for your feedback!')),
              );
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  void _showLicenses() {
    showLicensePage(
      context: context,
      applicationName: 'Voice Assistant',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.mic, size: 50),
    );
  }
}