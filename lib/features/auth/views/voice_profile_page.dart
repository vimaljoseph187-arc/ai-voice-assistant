import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:avatar_glow/avatar_glow.dart';
import '../controllers/voice_auth_controller.dart';

class VoiceProfilePage extends StatefulWidget {
  const VoiceProfilePage({super.key});

  @override
  State<VoiceProfilePage> createState() => _VoiceProfilePageState();
}

class _VoiceProfilePageState extends State<VoiceProfilePage> {
  final _nameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Profiles'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: Consumer<VoiceAuthController>(
        builder: (context, controller, child) {
          return Column(
            children: [
              _buildHeader(controller),
              Expanded(
                child: controller.profiles.isEmpty
                    ? _buildEmptyState()
                    : _buildProfileList(controller),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddProfileDialog,
        child: const Icon(Icons.add),
        backgroundColor: Colors.purple,
      ),
    );
  }

  Widget _buildHeader(VoiceAuthController controller) {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.purple.shade50,
      child: Column(
        children: [
          const Text(
            'Voice Authentication',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            '${controller.profiles.length} profile(s) added',
            style: TextStyle(color: Colors.grey.shade700),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.info, color: Colors.purple.shade300),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Say "Hey Assistant" then your name to activate',
                    style: TextStyle(color: Colors.purple.shade700),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.record_voice_over, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          const Text(
            'No Voice Profiles',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your voice to enable personalization',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileList(VoiceAuthController controller) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: controller.profiles.length,
      itemBuilder: (context, index) {
        final profile = controller.profiles[index];
        return Card(
          child: ListTile(
            leading: AvatarGlow(
              glowColor: Colors.purple,
              duration: const Duration(seconds: 2),
              repeat: true,
              child: CircleAvatar(
                backgroundColor: Colors.purple,
                child: Text(
                  profile.name[0].toUpperCase(),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
            title: Text(profile.name),
            subtitle: Text('Added: ${_formatDate(profile.createdAt)}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => controller.deleteProfile(profile.id),
            ),
          ),
        );
      },
    );
  }

  void _showAddProfileDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Voice Profile'),
        content: TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Your Name',
            hintText: 'Enter your name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_nameController.text.isNotEmpty) {
                context.read<VoiceAuthController>().addProfile(_nameController.text);
                Navigator.pop(context);
                _nameController.clear();
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}