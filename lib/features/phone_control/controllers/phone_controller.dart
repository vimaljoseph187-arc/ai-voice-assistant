import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/whatsapp_service.dart';
import '../services/app_launcher.dart';

class PhoneController extends ChangeNotifier {
  Future<String> executeCommand(String command, Map<String, dynamic> parameters) async {
    switch (command) {
      case 'open_app':
        final appName = parameters['app'] as String? ?? '';
        final opened = await AppLauncher.openApp(appName);
        return opened ? 'Opening $appName' : "Couldn't open $appName";

      case 'send_whatsapp':
        final contact = parameters['contact'] as String? ?? '';
        final message = parameters['message'] as String? ?? '';
        
        // Get contact number
        final phoneNumber = await _findContactNumber(contact);
        
        if (phoneNumber == null) {
          return "Couldn't find contact '$contact'";
        }
        
        final success = await WhatsAppService.sendMessage(
          phoneNumber: phoneNumber, // Now it's non-nullable
          message: message,
        );
        return success ? 'Message sent to $contact' : 'Failed to send message';

      case 'make_call':
        final number = parameters['number'] as String? ?? '';
        if (number.isEmpty) {
          return 'Please provide a phone number';
        }
        await _makePhoneCall(number);
        return 'Calling $number';

      case 'send_sms':
        final number = parameters['number'] as String? ?? '';
        final message = parameters['message'] as String? ?? '';
        
        if (number.isEmpty) {
          return 'Please provide a phone number';
        }
        if (message.isEmpty) {
          return 'Please provide a message';
        }
        
        await _sendSMS(number, message);
        return 'Opening SMS';

      default:
        return 'Command not recognized';
    }
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    try {
      final url = Uri.parse('tel:$phoneNumber');
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      } else {
        print('❌ Cannot launch phone app');
      }
    } catch (e) {
      print('❌ Error making call: $e');
    }
  }

  Future<void> _sendSMS(String phoneNumber, String message) async {
    try {
      final url = Uri.parse('sms:$phoneNumber?body=${Uri.encodeComponent(message)}');
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      } else {
        print('❌ Cannot launch SMS app');
      }
    } catch (e) {
      print('❌ Error sending SMS: $e');
    }
  }

  Future<String?> _findContactNumber(String contactName) async {
    // TODO: Implement actual contact lookup
    // For now, return a mock number or null
    if (contactName.toLowerCase() == 'john') {
      return '+1234567890';
    } else if (contactName.toLowerCase() == 'mom') {
      return '+0987654321';
    }
    return null; // Contact not found
  }

  // Alternative method with default contact
  Future<String> sendWhatsAppWithDefault(
    String contact, 
    String message, {
    String defaultNumber = '+1234567890',
  }) async {
    final phoneNumber = await _findContactNumber(contact) ?? defaultNumber;
    
    final success = await WhatsAppService.sendMessage(
      phoneNumber: phoneNumber,
      message: message,
    );
    
    return success 
        ? 'Message sent to $contact' 
        : 'Failed to send message';
  }
}