// import 'package:permission_handler/permission_handler.dart';

// class PermissionHandler {

//   static Future<bool> requestLocationPermission() async {
//     var status = await Permission.location.status;
    
//     if (status.isDenied) {
//       // Request permission
//       status = await Permission.location.request();
//     }
    
//     if (status.isPermanentlyDenied) {
//       // Open app settings if permanently denied
//       await openAppSettings();
//       return false;
//     }
    
//     return status.isGranted;
//   }

//   static Future<bool> requestMicrophone() async {
//     final status = await Permission.microphone.request();
//     return status.isGranted;
//   }

//   static Future<bool> requestNotification() async {
//     final status = await Permission.notification.request();
//     return status.isGranted;
//   }

//   static Future<bool> requestContacts() async {
//     final status = await Permission.contacts.request();
//     return status.isGranted;
//   }

//   static Future<bool> requestLocation() async {
//     final status = await Permission.location.request();
//     return status.isGranted;
//   }

//   static Future<bool> requestPhone() async {
//     final status = await Permission.phone.request();
//     return status.isGranted;
//   }

//   static Future<bool> requestSMS() async {
//     final status = await Permission.sms.request();
//     return status.isGranted;
//   }

//   static Future<bool> requestIgnoreBatteryOptimizations() async {
//     final status = await Permission.ignoreBatteryOptimizations.request();
//     return status.isGranted;
//   }

//   static Future<bool> requestScheduleExactAlarm() async {
//     final status = await Permission.scheduleExactAlarm.request();
//     return status.isGranted;
//   }

//   static Future<Map<Permission, PermissionStatus>> requestAll() async {
//     final permissions = [
//       Permission.microphone,
//       Permission.notification,
//       Permission.contacts,
//       Permission.location,
//       Permission.phone,
//       Permission.sms,
//       Permission.ignoreBatteryOptimizations,
//       Permission.scheduleExactAlarm,
//     ];

//     final results = await permissions.request();
//     return results;
//   }

//   static Future<bool> checkAllPermissions() async {
//     final microphone = await Permission.microphone.isGranted;
//     final notification = await Permission.notification.isGranted;
//     final contacts = await Permission.contacts.isGranted;
    
//     return microphone && notification && contacts;
//   }

//   static Future<void> openSettings() async {
//     await openAppSettings();
//   }
// }




import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionHandler {
  
  // Request location permission with proper handling
  static Future<bool> requestLocationPermission() async {
    var status = await Permission.location.status;
    
    if (status.isDenied) {
      // Request permission
      status = await Permission.location.request();
    }
    
    if (status.isPermanentlyDenied) {
      // Open app settings if permanently denied
      await openAppSettings();
      return false;
    }
    
    return status.isGranted;
  }

  // Request microphone permission
  static Future<bool> requestMicrophone() async {
    var status = await Permission.microphone.status;
    
    if (status.isDenied) {
      status = await Permission.microphone.request();
    }
    
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }
    
    return status.isGranted;
  }

  // Request notification permission
  static Future<bool> requestNotification() async {
    var status = await Permission.notification.status;
    
    if (status.isDenied) {
      status = await Permission.notification.request();
    }
    
    return status.isGranted; // Notifications don't have permanently denied state
  }

  // Request contacts permission
  static Future<bool> requestContacts() async {
    var status = await Permission.contacts.status;
    
    if (status.isDenied) {
      status = await Permission.contacts.request();
    }
    
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }
    
    return status.isGranted;
  }

  // Request location permission (simplified version)
  static Future<bool> requestLocation() async {
    var status = await Permission.location.status;
    
    if (status.isDenied) {
      status = await Permission.location.request();
    }
    
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }
    
    return status.isGranted;
  }

  // Request phone permission
  static Future<bool> requestPhone() async {
    var status = await Permission.phone.status;
    
    if (status.isDenied) {
      status = await Permission.phone.request();
    }
    
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }
    
    return status.isGranted;
  }

  // Request SMS permission
  static Future<bool> requestSMS() async {
    var status = await Permission.sms.status;
    
    if (status.isDenied) {
      status = await Permission.sms.request();
    }
    
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }
    
    return status.isGranted;
  }

  // Request ignore battery optimizations permission
  static Future<bool> requestIgnoreBatteryOptimizations() async {
    var status = await Permission.ignoreBatteryOptimizations.status;
    
    if (status.isDenied) {
      status = await Permission.ignoreBatteryOptimizations.request();
    }
    
    return status.isGranted; // This permission doesn't have permanently denied state
  }

  // Request schedule exact alarm permission
  static Future<bool> requestScheduleExactAlarm() async {
    var status = await Permission.scheduleExactAlarm.status;
    
    if (status.isDenied) {
      status = await Permission.scheduleExactAlarm.request();
    }
    
    return status.isGranted;
  }

  // Request all permissions at once
  static Future<Map<Permission, PermissionStatus>> requestAll() async {
    final permissions = [
      Permission.microphone,
      Permission.notification,
      Permission.contacts,
      Permission.location,
      Permission.phone,
      Permission.sms,
      Permission.ignoreBatteryOptimizations,
      Permission.scheduleExactAlarm,
    ];

    return await permissions.request();
  }

  // Check if all essential permissions are granted
  static Future<bool> checkAllPermissions() async {
    final microphone = await Permission.microphone.isGranted;
    final notification = await Permission.notification.isGranted;
    final contacts = await Permission.contacts.isGranted;
    final location = await Permission.location.isGranted;
    
    // Return true if essential permissions are granted
    return microphone && notification && contacts;
  }

  // Check specific permission status
  static Future<bool> isPermissionGranted(Permission permission) async {
    return await permission.isGranted;
  }

  // Get permission status
  static Future<PermissionStatus> getPermissionStatus(Permission permission) async {
    return await permission.status;
  }

  // Open app settings
  static Future<void> openSettings() async {
    await openAppSettings();
  }

  // Show rationale dialog for permission
  static Future<bool> showPermissionRationale(
    BuildContext context,
    String title,
    String message,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    
    return result ?? false;
  }
}