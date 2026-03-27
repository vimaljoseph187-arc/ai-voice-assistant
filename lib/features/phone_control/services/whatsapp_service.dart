import 'package:url_launcher/url_launcher.dart';
import 'package:whatsapp_unilink/whatsapp_unilink.dart';

class WhatsAppService {
  static Future<bool> isWhatsAppInstalled() async {
    try {
      const testUrl = 'whatsapp://send';
      return await canLaunchUrl(Uri.parse(testUrl));
    } catch (e) {
      return false;
    }
  }

  static Future<bool> sendMessage({
    required String phoneNumber,
    required String message,
  }) async {
    try {
      // Clean phone number
      String cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
      if (cleanNumber.startsWith('+')) {
        cleanNumber = cleanNumber.substring(1);
      }

      // Create WhatsApp link
      final link = WhatsAppUnilink(
        phoneNumber: cleanNumber,
        text: message,
      );

      final url = link.asUri();
      
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
        return true;
      }
      return false;
    } catch (e) {
      print('WhatsApp error: $e');
      return false;
    }
  }

  static Future<bool> openWhatsApp() async {
    try {
      const url = 'whatsapp://';
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}