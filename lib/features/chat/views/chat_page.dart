import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:avatar_glow/avatar_glow.dart';
import '../controllers/chat_controller.dart';
import '../../../core/services/grammar_service.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with WidgetsBindingObserver {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  String _grammarTip = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final controller = context.read<ChatController>();
      if (controller.continuousMode) {
        controller.startListening();
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Chat Assistant'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          Consumer<ChatController>(
            builder: (context, controller, child) {
              return IconButton(
                icon: Icon(
                  controller.continuousMode 
                      ? Icons.mic 
                      : Icons.mic_off,
                  color: controller.continuousMode ? Colors.white : Colors.grey.shade300,
                ),
                onPressed: () => controller.toggleContinuousMode(),
                tooltip: controller.continuousMode 
                    ? 'Continuous mode ON' 
                    : 'Continuous mode OFF',
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.settings),
            onSelected: (value) {
              final controller = context.read<ChatController>();
              if (value == 'clear') {
                controller.clearChat();
              } else if (value == 'auto_correct') {
                controller.toggleAutoCorrect(!controller.autoCorrect);
              } else if (value == 'enhance') {
                controller.toggleEnhanceMessages(!controller.enhanceMessages);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'auto_correct',
                child: Row(
                  children: [
                    Icon(
                      context.watch<ChatController>().autoCorrect
                          ? Icons.check_box
                          : Icons.check_box_outline_blank,
                      color: Colors.blue,
                    ),
                    const SizedBox(width: 8),
                    const Text('Auto-correct grammar'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'enhance',
                child: Row(
                  children: [
                    Icon(
                      context.watch<ChatController>().enhanceMessages
                          ? Icons.check_box
                          : Icons.check_box_outline_blank,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 8),
                    const Text('Enhance messages'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'clear',
                child: Row(
                  children: [
                    Icon(Icons.clear_all, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Clear chat'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<ChatController>(
        builder: (context, controller, child) {
          _scrollToBottom();
          
          return Column(
            children: [
              _buildStatusBar(controller),
              if (_grammarTip.isNotEmpty) _buildGrammarTip(),
              Expanded(
                child: controller.messages.isEmpty
                    ? _buildEmptyState(controller)
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: controller.messages.length,
                        itemBuilder: (context, index) {
                          final message = controller.messages[index];
                          return _buildMessageBubble(message);
                        },
                      ),
              ),
              _buildInputArea(controller),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatusBar(ChatController controller) {
    String statusText = '';
    Color statusColor = Colors.grey;
    IconData statusIcon = Icons.circle;

    if (controller.isSpeaking) {
      statusText = 'Speaking...';
      statusColor = Colors.orange;
      statusIcon = Icons.record_voice_over;
    } else if (controller.isListening) {
      statusText = 'Listening...';
      statusColor = Colors.green;
      statusIcon = Icons.mic;
    } else if (controller.continuousMode) {
      statusText = 'Continuous mode - waiting for speech';
      statusColor = Colors.blue;
      statusIcon = Icons.pause_circle_filled;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: statusColor.withOpacity(0.1),
      child: Row(
        children: [
          Icon(statusIcon, color: statusColor, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              statusText,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ),
          if (controller.continuousMode)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'CONTINUOUS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGrammarTip() {
    return Container(
      padding: const EdgeInsets.all(8),
      color: Colors.amber.shade100,
      child: Row(
        children: [
          Icon(Icons.lightbulb, color: Colors.amber.shade800, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _grammarTip,
              style: TextStyle(color: Colors.amber.shade900, fontSize: 12),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 16),
            onPressed: () => setState(() => _grammarTip = ''),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ChatController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'Start a conversation',
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              controller.continuousMode
                  ? 'I\'m listening... just start speaking!'
                  : 'Tap the microphone button and start speaking, or type your message below.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
          ),
          if (controller.continuousMode) ...[
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.mic, color: Colors.blue.shade700),
                  const SizedBox(width: 8),
                  Text(
                    'Continuous mode active',
                    style: TextStyle(color: Colors.blue.shade700),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser)
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.blue.shade100,
              child: const Icon(Icons.smart_toy, size: 16, color: Colors.blue),
            ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: message.isUser ? Colors.blue : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(16).copyWith(
                  bottomLeft: message.isUser ? const Radius.circular(16) : Radius.zero,
                  bottomRight: !message.isUser ? const Radius.circular(16) : Radius.zero,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message.isVoiceMessage)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.mic,
                            size: 12,
                            color: message.isUser ? Colors.white70 : Colors.grey.shade600,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Voice',
                            style: TextStyle(
                              fontSize: 10,
                              color: message.isUser ? Colors.white70 : Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (message.isCorrected && message.originalText != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '✨ "${message.originalText}"',
                        style: TextStyle(
                          fontSize: 10,
                          color: message.isUser ? Colors.white70 : Colors.grey.shade600,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  Text(
                    message.text,
                    style: TextStyle(
                      color: message.isUser ? Colors.white : Colors.black87,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        DateFormat('h:mm a').format(message.timestamp),
                        style: TextStyle(
                          fontSize: 10,
                          color: message.isUser ? Colors.white70 : Colors.grey.shade600,
                        ),
                      ),
                      if (message.isUser && message.isVoiceMessage) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.check_circle,
                          size: 10,
                          color: message.isUser ? Colors.white70 : Colors.grey.shade600,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (message.isUser) const SizedBox(width: 8),
          if (message.isUser)
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.green.shade100,
              child: const Icon(Icons.person, size: 16, color: Colors.green),
            ),
        ],
      ),
    );
  }

  Widget _buildInputArea(ChatController controller) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Voice input button
            AvatarGlow(
              glowColor: controller.isListening 
                  ? Colors.red 
                  : controller.continuousMode 
                      ? Colors.blue 
                      : Colors.transparent,
              duration: const Duration(seconds: 2),
              repeat: controller.isListening,
              child: Material(
                elevation: controller.isListening ? 8 : 2,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: () {
                    if (controller.isListening) {
                      controller.stopListening();
                    } else {
                      controller.startListening();
                    }
                  },
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: controller.isListening 
                          ? Colors.red 
                          : controller.continuousMode 
                              ? Colors.blue 
                              : Colors.grey,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      controller.isListening ? Icons.stop : Icons.mic,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            
            const SizedBox(width: 8),
            
            // Text input field
            Expanded(
              child: TextField(
                controller: _messageController,
                focusNode: _focusNode,
                decoration: InputDecoration(
                  hintText: controller.continuousMode 
                      ? 'Type or speak...' 
                      : 'Type your message...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.help_outline),
                    onPressed: () => _showGrammarTip(_messageController.text),
                  ),
                ),
                onChanged: (text) {
                  if (text.isNotEmpty) {
                    final tip = GrammarService.getGrammarTip(text);
                    setState(() => _grammarTip = tip);
                  } else {
                    setState(() => _grammarTip = '');
                  }
                },
                onSubmitted: (text) => _sendMessage(controller, text),
                maxLines: null,
              ),
            ),
            
            const SizedBox(width: 8),
            
            // Send button
            Material(
              elevation: 2,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: () => _sendMessage(controller, _messageController.text),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.send, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _sendMessage(ChatController controller, String text) {
    if (text.trim().isEmpty) return;
    
    controller.sendTextMessage(text);
    _messageController.clear();
    setState(() => _grammarTip = '');
    _focusNode.unfocus();
  }

  void _showGrammarTip(String text) {
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Type a message to see grammar tips!'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final tip = GrammarService.getGrammarTip(text);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Grammar Tip'),
        content: Text(tip.isNotEmpty ? tip : 'Your grammar looks good! ✨'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}