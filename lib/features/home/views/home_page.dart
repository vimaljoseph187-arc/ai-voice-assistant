// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:avatar_glow/avatar_glow.dart';
// import 'package:lottie/lottie.dart';
// import '../controllers/home_controller.dart';
// import '../../chat/views/chat_page.dart';
// import '../../settings/views/settings_page.dart';

// class HomePage extends StatelessWidget {
//   const HomePage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [Colors.blue.shade50, Colors.white],
//           ),
//         ),
//         child: SafeArea(
//           child: Column(
//             children: [
//               _buildAppBar(context),
//               Expanded(
//                 child: Consumer<HomeController>(
//                   builder: (context, controller, child) {
//                     return Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         _buildAvatar(controller),
//                         const SizedBox(height: 40),
//                         _buildStatusText(controller),
//                         const SizedBox(height: 20),
//                         _buildWakeWordIndicator(controller),
//                         const SizedBox(height: 40),
//                         _buildQuickActions(context),
//                       ],
//                     );
//                   },
//                 ),
//               ),
//               _buildBottomNav(context),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildAppBar(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           const Text(
//             'Voice Assistant',
//             style: TextStyle(
//               fontSize: 24,
//               fontWeight: FontWeight.bold,
//               color: Colors.blue,
//             ),
//           ),
//           Row(
//             children: [
//               IconButton(
//                 icon: const Icon(Icons.notifications, color: Colors.blue),
//                 onPressed: () => Navigator.pushNamed(context, '/reminders'),
//               ),
//               IconButton(
//                 icon: const Icon(Icons.person, color: Colors.blue),
//                 onPressed: () => Navigator.pushNamed(context, '/profiles'),
//               ),
//               IconButton(
//                 icon: const Icon(Icons.settings, color: Colors.blue),
//                 onPressed: () => Navigator.pushNamed(context, '/settings'),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildAvatar(HomeController controller) {
//     return AvatarGlow(
//       glowColor: controller.isListening 
//           ? Colors.red 
//           : controller.wakeWordDetected 
//               ? Colors.green 
//               : Colors.blue,
//       duration: const Duration(seconds: 2),
//       repeat: controller.isListening || controller.wakeWordDetected,
//       child: Container(
//         width: 150,
//         height: 150,
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           color: Colors.white,
//           boxShadow: [
//             BoxShadow(
//               color: Colors.blue.withOpacity(0.3),
//               blurRadius: 20,
//               spreadRadius: 5,
//             ),
//           ],
//         ),
//         child: Lottie.asset(
//           controller.isListening 
//               ? 'assets/animations/listening.json'
//               : 'assets/animations/speaking.json',
//           width: 100,
//           height: 100,
//         ),
//       ),
//     );
//   }

//   Widget _buildStatusText(HomeController controller) {
//     String status = '';
//     Color color = Colors.grey;

//     if (controller.isListening) {
//       status = 'Listening...';
//       color = Colors.red;
//     } else if (controller.isSpeaking) {
//       status = 'Speaking...';
//       color = Colors.orange;
//     } else if (controller.wakeWordDetected) {
//       status = 'Wake word detected!';
//       color = Colors.green;
//     } else {
//       status = 'Say "Hey Assistant" to start';
//       color = Colors.blue;
//     }

//     return Text(
//       status,
//       style: TextStyle(
//         fontSize: 18,
//         color: color,
//         fontWeight: FontWeight.w500,
//       ),
//     );
//   }

//   Widget _buildWakeWordIndicator(HomeController controller) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(30),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.2),
//             blurRadius: 10,
//           ),
//         ],
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(
//             Icons.power_settings_new,
//             color: controller.wakeWordEnabled ? Colors.green : Colors.red,
//             size: 20,
//           ),
//           const SizedBox(width: 8),
//           Text(
//             controller.wakeWordEnabled 
//                 ? 'Wake word: "Hey Assistant"' 
//                 : 'Wake word disabled',
//             style: const TextStyle(fontSize: 14),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildQuickActions(BuildContext context) {
//     return Column(
//       children: [
//         const Text(
//           'Quick Actions',
//           style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//         ),
//         const SizedBox(height: 16),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//           children: [
//             _buildQuickActionButton(
//               icon: Icons.chat,
//               label: 'Chat',
//               color: Colors.blue,
//               onTap: () => Navigator.pushNamed(context, '/chat'),
//             ),
//             _buildQuickActionButton(
//               icon: Icons.map,
//               label: 'Maps',
//               color: Colors.green,
//               onTap: () => Navigator.pushNamed(context, '/maps'),
//             ),
//             _buildQuickActionButton(
//               icon: Icons.alarm,
//               label: 'Reminders',
//               color: Colors.orange,
//               onTap: () => Navigator.pushNamed(context, '/reminders'),
//             ),
//             _buildQuickActionButton(
//               icon: Icons.person,
//               label: 'Profile',
//               color: Colors.purple,
//               onTap: () => Navigator.pushNamed(context, '/profiles'),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _buildQuickActionButton({
//     required IconData icon,
//     required String label,
//     required Color color,
//     required VoidCallback onTap,
//   }) {
//     return InkWell(
//       onTap: onTap,
//       child: Column(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.1),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(icon, color: color, size: 30),
//           ),
//           const SizedBox(height: 4),
//           Text(label, style: TextStyle(color: color, fontSize: 12)),
//         ],
//       ),
//     );
//   }

//   Widget _buildBottomNav(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//         children: [
//           _buildNavItem(Icons.home, 'Home', true),
//           _buildNavItem(Icons.chat, 'Chat', false),
//           _buildNavItem(Icons.map, 'Maps', false),
//           _buildNavItem(Icons.alarm, 'Reminders', false),
//         ],
//       ),
//     );
//   }

//   Widget _buildNavItem(IconData icon, String label, bool isSelected) {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Icon(
//           icon,
//           color: isSelected ? Colors.blue : Colors.grey,
//         ),
//         Text(
//           label,
//           style: TextStyle(
//             color: isSelected ? Colors.blue : Colors.grey,
//             fontSize: 10,
//           ),
//         ),
//       ],
//     );
//   }
// }



// lib/features/home/views/home_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:avatar_glow/avatar_glow.dart';
import '../controllers/home_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeController(),
      child: Consumer<HomeController>(
        builder: (context, controller, child) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Voice Assistant'),
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              actions: [
                // Assistant status indicator
                Container(
                  margin: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: controller.isAssistantActive 
                              ? Colors.green 
                              : Colors.red,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        controller.isAssistantActive ? 'Active' : 'Inactive',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Assistant control button
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Text(
                            controller.isAssistantActive 
                                ? 'Assistant is listening for "Hey Assistant"' 
                                : 'Assistant is off',
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () {
                              if (controller.isAssistantActive) {
                                controller.stopAssistant();
                              } else {
                                controller.startAssistant();
                              }
                            },
                            icon: Icon(
                              controller.isAssistantActive 
                                  ? Icons.stop 
                                  : Icons.play_arrow,
                            ),
                            label: Text(
                              controller.isAssistantActive 
                                  ? 'Stop Assistant' 
                                  : 'Start Assistant',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: controller.isAssistantActive 
                                  ? Colors.red 
                                  : Colors.green,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 50),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Voice input visualization
                  if (controller.isListening)
                    AvatarGlow(
                      
                      // endRadius: 80,
                      duration: const Duration(milliseconds: 2000),
                      repeat: true,
                      child: const CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.blue,
                        child: Icon(
                          Icons.mic,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  
                  const SizedBox(height: 20),
                  
                  // Last command
                  if (controller.lastCommand.isNotEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'You said:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              controller.lastCommand,
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                  
                  const SizedBox(height: 16),
                  
                  // AI response
                  if (controller.responseText.isNotEmpty)
                    Card(
                      color: Colors.blue.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Assistant:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              controller.responseText,
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Quick action buttons
            bottomNavigationBar: BottomAppBar(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildNavButton(
                      context,
                      Icons.chat,
                      'Chat',
                      '/chat',
                    ),
                    _buildNavButton(
                      context,
                      Icons.alarm,
                      'Reminders',
                      '/reminders',
                    ),
                    _buildNavButton(
                      context,
                      Icons.map,
                      'Maps',
                      '/maps',
                    ),
                    _buildNavButton(
                      context,
                      Icons.person,
                      'Profile',
                      '/profiles',
                    ),
                    _buildNavButton(
                      context,
                      Icons.settings,
                      'Settings',
                      '/settings',
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNavButton(
    BuildContext context,
    IconData icon,
    String label,
    String route,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(icon),
          onPressed: () => Navigator.pushNamed(context, route),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10),
        ),
      ],
    );
  }
}