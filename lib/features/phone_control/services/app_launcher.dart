import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:android_intent_plus/android_intent.dart';

class AppInfo {
  final String name;
  final String package;
  final String scheme;
  final IconData icon;
  final String category;

  AppInfo({
    required this.name,
    required this.package,
    required this.scheme,
    required this.icon,
    required this.category,
  });
}

class AppLauncher {
  static final Map<String, AppInfo> _apps = {
    // Social Media
    'whatsapp': AppInfo(
      name: 'WhatsApp',
      package: 'com.whatsapp',
      scheme: 'whatsapp://',
      icon: Icons.message,
      category: 'Social',
    ),
    'telegram': AppInfo(
      name: 'Telegram',
      package: 'org.telegram.messenger',
      scheme: 'tg://',
      icon: Icons.telegram,
      category: 'Social',
    ),
    'twitter': AppInfo(
      name: 'Twitter',
      package: 'com.twitter.android',
      scheme: 'twitter://',
      icon: Icons.tag,
      category: 'Social',
    ),
    'facebook': AppInfo(
      name: 'Facebook',
      package: 'com.facebook.katana',
      scheme: 'fb://',
      icon: Icons.facebook,
      category: 'Social',
    ),
    'instagram': AppInfo(
      name: 'Instagram',
      package: 'com.instagram.android',
      scheme: 'instagram://',
      icon: Icons.camera_alt,
      category: 'Social',
    ),
    'snapchat': AppInfo(
      name: 'Snapchat',
      package: 'com.snapchat.android',
      scheme: 'snapchat://',
      icon: Icons.bolt,
      category: 'Social',
    ),
    'linkedin': AppInfo(
      name: 'LinkedIn',
      package: 'com.linkedin.android',
      scheme: 'linkedin://',
      icon: Icons.business,
      category: 'Social',
    ),
    'pinterest': AppInfo(
      name: 'Pinterest',
      package: 'com.pinterest',
      scheme: 'pinterest://',
      icon: Icons.image,
      category: 'Social',
    ),
    'tiktok': AppInfo(
      name: 'TikTok',
      package: 'com.zhiliaoapp.musically',
      scheme: 'tiktok://',
      icon: Icons.music_note,
      category: 'Social',
    ),

    // Communication
    'gmail': AppInfo(
      name: 'Gmail',
      package: 'com.google.android.gm',
      scheme: 'googlegmail://',
      icon: Icons.email,
      category: 'Communication',
    ),
    'outlook': AppInfo(
      name: 'Outlook',
      package: 'com.microsoft.office.outlook',
      scheme: 'ms-outlook://',
      icon: Icons.email,
      category: 'Communication',
    ),
    'zoom': AppInfo(
      name: 'Zoom',
      package: 'us.zoom.videomeetings',
      scheme: 'zoommtg://',
      icon: Icons.video_call,
      category: 'Communication',
    ),
    'teams': AppInfo(
      name: 'Microsoft Teams',
      package: 'com.microsoft.teams',
      scheme: 'msteams://',
      icon: Icons.groups,
      category: 'Communication',
    ),
    'slack': AppInfo(
      name: 'Slack',
      package: 'com.Slack',
      scheme: 'slack://',
      icon: Icons.message,
      category: 'Communication',
    ),
    'discord': AppInfo(
      name: 'Discord',
      package: 'com.discord',
      scheme: 'discord://',
      icon: Icons.headset,
      category: 'Communication',
    ),

    // Entertainment
    'youtube': AppInfo(
      name: 'YouTube',
      package: 'com.google.android.youtube',
      scheme: 'youtube://',
      icon: Icons.play_circle,
      category: 'Entertainment',
    ),
    'netflix': AppInfo(
      name: 'Netflix',
      package: 'com.netflix.mediaclient',
      scheme: 'netflix://',
      icon: Icons.movie,
      category: 'Entertainment',
    ),
    'prime video': AppInfo(
      name: 'Prime Video',
      package: 'com.amazon.avod.thirdpartyclient',
      scheme: 'primevideo://',
      icon: Icons.play_circle,
      category: 'Entertainment',
    ),
    'hotstar': AppInfo(
      name: 'Hotstar',
      package: 'in.startv.hotstar',
      scheme: 'hotstar://',
      icon: Icons.play_circle,
      category: 'Entertainment',
    ),
    'spotify': AppInfo(
      name: 'Spotify',
      package: 'com.spotify.music',
      scheme: 'spotify://',
      icon: Icons.music_note,
      category: 'Entertainment',
    ),
    'gaana': AppInfo(
      name: 'Gaana',
      package: 'com.gaana',
      scheme: 'gaana://',
      icon: Icons.music_note,
      category: 'Entertainment',
    ),
    'wynk': AppInfo(
      name: 'Wynk Music',
      package: 'com.bsbportal.music',
      scheme: 'wynk://',
      icon: Icons.music_note,
      category: 'Entertainment',
    ),
    'jiosaavn': AppInfo(
      name: 'JioSaavn',
      package: 'com.jio.media.jiobeats',
      scheme: 'saavn://',
      icon: Icons.music_note,
      category: 'Entertainment',
    ),

    // Productivity
    'chrome': AppInfo(
      name: 'Chrome',
      package: 'com.android.chrome',
      scheme: 'googlechrome://',
      icon: Icons.language,
      category: 'Productivity',
    ),
    'firefox': AppInfo(
      name: 'Firefox',
      package: 'org.mozilla.firefox',
      scheme: 'firefox://',
      icon: Icons.language,
      category: 'Productivity',
    ),
    'edge': AppInfo(
      name: 'Microsoft Edge',
      package: 'com.microsoft.emmx',
      scheme: 'microsoft-edge://',
      icon: Icons.language,
      category: 'Productivity',
    ),
    'drive': AppInfo(
      name: 'Google Drive',
      package: 'com.google.android.apps.docs',
      scheme: 'googledrive://',
      icon: Icons.cloud,
      category: 'Productivity',
    ),
    'dropbox': AppInfo(
      name: 'Dropbox',
      package: 'com.dropbox.android',
      scheme: 'dbx://',
      icon: Icons.cloud,
      category: 'Productivity',
    ),
    'onedrive': AppInfo(
      name: 'OneDrive',
      package: 'com.microsoft.skydrive',
      scheme: 'ms-onedrive://',
      icon: Icons.cloud,
      category: 'Productivity',
    ),
    'notes': AppInfo(
      name: 'Google Keep',
      package: 'com.google.android.keep',
      scheme: 'keep://',
      icon: Icons.note,
      category: 'Productivity',
    ),
    'calendar': AppInfo(
      name: 'Google Calendar',
      package: 'com.google.android.calendar',
      scheme: 'content://com.android.calendar/',
      icon: Icons.calendar_month,
      category: 'Productivity',
    ),
    'tasks': AppInfo(
      name: 'Google Tasks',
      package: 'com.google.android.apps.tasks',
      scheme: 'tasks://',
      icon: Icons.checklist,
      category: 'Productivity',
    ),
    'calculator': AppInfo(
      name: 'Calculator',
      package: 'com.google.android.calculator',
      scheme: 'calculator://',
      icon: Icons.calculate,
      category: 'Productivity',
    ),
    'clock': AppInfo(
      name: 'Clock',
      package: 'com.google.android.deskclock',
      scheme: 'clock://',
      icon: Icons.access_time,
      category: 'Productivity',
    ),

    // Maps & Navigation
    'maps': AppInfo(
      name: 'Google Maps',
      package: 'com.google.android.apps.maps',
      scheme: 'google.navigation://',
      icon: Icons.map,
      category: 'Navigation',
    ),
    'waze': AppInfo(
      name: 'Waze',
      package: 'com.waze',
      scheme: 'waze://',
      icon: Icons.traffic,
      category: 'Navigation',
    ),
    'uber': AppInfo(
      name: 'Uber',
      package: 'com.ubercab',
      scheme: 'uber://',
      icon: Icons.directions_car,
      category: 'Navigation',
    ),
    'ola': AppInfo(
      name: 'Ola',
      package: 'com.olacabs.customer',
      scheme: 'ola://',
      icon: Icons.directions_car,
      category: 'Navigation',
    ),

    // Shopping
    'amazon': AppInfo(
      name: 'Amazon',
      package: 'com.amazon.mShop.android.shopping',
      scheme: 'amazon://',
      icon: Icons.shopping_cart,
      category: 'Shopping',
    ),
    'flipkart': AppInfo(
      name: 'Flipkart',
      package: 'com.flipkart.android',
      scheme: 'flipkart://',
      icon: Icons.shopping_cart,
      category: 'Shopping',
    ),
    'myntra': AppInfo(
      name: 'Myntra',
      package: 'com.myntra.android',
      scheme: 'myntra://',
      icon: Icons.shopping_bag,
      category: 'Shopping',
    ),
    'ajio': AppInfo(
      name: 'Ajio',
      package: 'com.ajio',
      scheme: 'ajio://',
      icon: Icons.shopping_bag,
      category: 'Shopping',
    ),
    'meesho': AppInfo(
      name: 'Meesho',
      package: 'com.meesho.supply',
      scheme: 'meesho://',
      icon: Icons.shopping_bag,
      category: 'Shopping',
    ),

    // Payments
    'phonepe': AppInfo(
      name: 'PhonePe',
      package: 'com.phonepe.app',
      scheme: 'phonepe://',
      icon: Icons.payment,
      category: 'Payments',
    ),
    'gpay': AppInfo(
      name: 'Google Pay',
      package: 'com.google.android.apps.nbu.paisa.user',
      scheme: 'tez://',
      icon: Icons.payment,
      category: 'Payments',
    ),
    'paytm': AppInfo(
      name: 'Paytm',
      package: 'net.one97.paytm',
      scheme: 'paytm://',
      icon: Icons.payment,
      category: 'Payments',
    ),
    'amazon pay': AppInfo(
      name: 'Amazon Pay',
      package: 'com.amazon.mShop.android.shopping',
      scheme: 'amazon://',
      icon: Icons.payment,
      category: 'Payments',
    ),

    // Food Delivery
    'zomato': AppInfo(
      name: 'Zomato',
      package: 'com.application.zomato',
      scheme: 'zomato://',
      icon: Icons.restaurant,
      category: 'Food',
    ),
    'swiggy': AppInfo(
      name: 'Swiggy',
      package: 'in.swiggy.android',
      scheme: 'swiggy://',
      icon: Icons.delivery_dining,
      category: 'Food',
    ),
    'uber eats': AppInfo(
      name: 'Uber Eats',
      package: 'com.ubercab.eats',
      scheme: 'ubereats://',
      icon: Icons.food_bank,
      category: 'Food',
    ),

    // Travel
    'irctc': AppInfo(
      name: 'IRCTC',
      package: 'com.cris.irctc',
      scheme: 'irctc://',
      icon: Icons.train,
      category: 'Travel',
    ),
    'make my trip': AppInfo(
      name: 'MakeMyTrip',
      package: 'com.makemytrip',
      scheme: 'makemytrip://',
      icon: Icons.flight,
      category: 'Travel',
    ),
    'goibibo': AppInfo(
      name: 'Goibibo',
      package: 'com.goibibo',
      scheme: 'goibibo://',
      icon: Icons.hotel,
      category: 'Travel',
    ),

    // Health & Fitness
    'fitbit': AppInfo(
      name: 'Fitbit',
      package: 'com.fitbit.FitbitMobile',
      scheme: 'fitbit://',
      icon: Icons.fitness_center,
      category: 'Health',
    ),
    'strava': AppInfo(
      name: 'Strava',
      package: 'com.strava',
      scheme: 'strava://',
      icon: Icons.directions_run,
      category: 'Health',
    ),

    // News
    'google news': AppInfo(
      name: 'Google News',
      package: 'com.google.android.apps.magazines',
      scheme: 'google.news://',
      icon: Icons.newspaper,
      category: 'News',
    ),
    'inshorts': AppInfo(
      name: 'Inshorts',
      package: 'com.nis.app',
      scheme: 'inshorts://',
      icon: Icons.newspaper,
      category: 'News',
    ),

    // System Apps
    'settings': AppInfo(
      name: 'Settings',
      package: 'com.android.settings',
      scheme: 'app-settings://',
      icon: Icons.settings,
      category: 'System',
    ),
    'camera': AppInfo(
      name: 'Camera',
      package: 'com.android.camera',
      scheme: 'camera://',
      icon: Icons.camera_alt,
      category: 'System',
    ),
    'gallery': AppInfo(
      name: 'Gallery',
      package: 'com.android.gallery3d',
      scheme: 'photos://',
      icon: Icons.photo,
      category: 'System',
    ),
    'contacts': AppInfo(
      name: 'Contacts',
      package: 'com.android.contacts',
      scheme: 'contacts://',
      icon: Icons.contacts,
      category: 'System',
    ),
    'phone': AppInfo(
      name: 'Phone',
      package: 'com.android.dialer',
      scheme: 'tel://',
      icon: Icons.phone,
      category: 'System',
    ),
    'messages': AppInfo(
      name: 'Messages',
      package: 'com.android.mms',
      scheme: 'sms://',
      icon: Icons.message,
      category: 'System',
    ),
    'files': AppInfo(
      name: 'Files',
      package: 'com.android.documentsui',
      scheme: 'content://',
      icon: Icons.folder,
      category: 'System',
    ),
  };

  static Future<bool> openApp(String appName) async {
    final appKey = appName.toLowerCase().trim();
    final appInfo = _apps[appKey] ?? _findClosestMatch(appKey);

    if (appInfo == null) {
      print('❌ No app found for: $appName');
      return false;
    }

    print('📱 Opening app: ${appInfo.name}');

    // Try URL scheme first (fastest)
    try {
      final uri = Uri.parse(appInfo.scheme);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        print('✅ Opened via scheme: ${appInfo.scheme}');
        return true;
      }
    } catch (e) {
      print('❌ Scheme failed: $e');
    }

    // Try package name for Android - FIXED: Removed dependency on navigatorKey
    try {
      final intent = AndroidIntent(
        action: 'android.intent.action.MAIN',
        package: appInfo.package,
      );
      await intent.launch();
      print('✅ Opened via package: ${appInfo.package}');
      return true;
    } catch (e) {
      print('❌ Package launch failed: $e');
    }

    // Try market link as last resort
    try {
      final marketUri = Uri.parse('market://details?id=${appInfo.package}');
      if (await canLaunchUrl(marketUri)) {
        await launchUrl(marketUri);
        print('✅ Opened Play Store for: ${appInfo.package}');
        return true;
      }
    } catch (e) {
      print('❌ Market link failed: $e');
    }

    return false;
  }

  static AppInfo? _findClosestMatch(String query) {
    // Try exact match first
    for (var entry in _apps.entries) {
      if (entry.key.contains(query) || query.contains(entry.key)) {
        return entry.value;
      }
    }

    // Try partial match
    for (var entry in _apps.entries) {
      if (entry.value.name.toLowerCase().contains(query)) {
        return entry.value;
      }
    }

    return null;
  }

  static List<AppInfo> getAppsByCategory(String category) {
    return _apps.values.where((app) => app.category == category).toList();
  }

  static List<String> getAllAppNames() {
    return _apps.keys.toList();
  }

  static List<AppInfo> getAllApps() {
    return _apps.values.toList();
  }

  static List<String> getCategories() {
    return _apps.values.map((app) => app.category).toSet().toList();
  }

  // Alternative method that accepts context if needed
  static Future<bool> openAppWithContext(String appName, BuildContext context) async {
    final appKey = appName.toLowerCase().trim();
    final appInfo = _apps[appKey] ?? _findClosestMatch(appKey);

    if (appInfo == null) {
      print('❌ No app found for: $appName');
      return false;
    }

    print('📱 Opening app: ${appInfo.name}');

    // Try URL scheme first
    try {
      final uri = Uri.parse(appInfo.scheme);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return true;
      }
    } catch (e) {
      print('❌ Scheme failed: $e');
    }

    // Try package name
    try {
      final intent = AndroidIntent(
        action: 'android.intent.action.MAIN',
        package: appInfo.package,
      );
      await intent.launch();
      return true;
    } catch (e) {
      print('❌ Package launch failed: $e');
    }

    return false;
  }
}