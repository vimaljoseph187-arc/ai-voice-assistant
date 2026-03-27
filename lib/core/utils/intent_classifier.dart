enum IntentType {
  openApp,
  sendMessage,
  makeCall,
  setReminder,
  navigate,
  weather,
  time,
  date,
  joke,
  fact,
  deviceControl,
  conversation,
}

class Intent {
  final IntentType type;
  final Map<String, dynamic> parameters;
  final double confidence;

  Intent({
    required this.type,
    this.parameters = const {},
    this.confidence = 1.0,
  });
}

class IntentClassifier {
  Intent classifyIntent(String query) {
    final lowerQuery = query.toLowerCase();

    // Open app intents
    if (lowerQuery.contains('open')) {
      final appName = _extractAppName(lowerQuery);
      return Intent(
        type: IntentType.openApp,
        parameters: {'app': appName ?? ''},
      );
    }

    // Message intents
    if (lowerQuery.contains('send') && 
        (lowerQuery.contains('message') || lowerQuery.contains('whatsapp'))) {
      final contact = _extractContact(lowerQuery);
      final message = _extractMessage(lowerQuery);
      return Intent(
        type: IntentType.sendMessage,
        parameters: {'contact': contact ?? '', 'message': message ?? ''},
      );
    }

    // Call intents
    if (lowerQuery.contains('call')) {
      final contact = _extractContact(lowerQuery);
      return Intent(
        type: IntentType.makeCall,
        parameters: {'contact': contact ?? ''},
      );
    }

    // Reminder intents
    if (lowerQuery.contains('remind') || lowerQuery.contains('reminder')) {
      final task = _extractTask(lowerQuery);
      final time = _extractTime(lowerQuery);
      return Intent(
        type: IntentType.setReminder,
        parameters: {'task': task ?? '', 'time': time ?? ''},
      );
    }

    // Navigation intents
    if (lowerQuery.contains('navigate') || 
        lowerQuery.contains('directions') ||
        lowerQuery.contains('go to')) {
      final destination = _extractDestination(lowerQuery);
      return Intent(
        type: IntentType.navigate,
        parameters: {'destination': destination ?? ''},
      );
    }

    // Weather intents
    if (lowerQuery.contains('weather')) {
      final city = _extractCity(lowerQuery);
      return Intent(
        type: IntentType.weather,
        parameters: {'city': city ?? ''},
      );
    }

    // Time & Date intents
    if (lowerQuery.contains('time')) {
      return Intent(type: IntentType.time);
    }
    if (lowerQuery.contains('date')) {
      return Intent(type: IntentType.date);
    }

    // Fun intents
    if (lowerQuery.contains('joke')) {
      return Intent(type: IntentType.joke);
    }
    if (lowerQuery.contains('fact')) {
      return Intent(type: IntentType.fact);
    }

    // Device control
    if (lowerQuery.contains('flashlight') || 
        lowerQuery.contains('bluetooth') ||
        lowerQuery.contains('wifi')) {
      return Intent(
        type: IntentType.deviceControl,
        parameters: {'action': _extractDeviceAction(lowerQuery)},
      );
    }

    // Default to conversation
    return Intent(type: IntentType.conversation);
  }

  String? _extractAppName(String query) {
    final patterns = [
      RegExp(r'open\s+(\w+)'),
      RegExp(r'launch\s+(\w+)'),
    ];
    for (final pattern in patterns) {
      final match = pattern.firstMatch(query);
      if (match != null) {
        return match.group(1);
      }
    }
    return null;
  }

  String? _extractContact(String query) {
    final patterns = [
      RegExp(r'(?:to|for)\s+(\w+)'),
      RegExp(r'(?:call|message|whatsapp)\s+(\w+)'),
    ];
    for (final pattern in patterns) {
      final match = pattern.firstMatch(query);
      if (match != null) {
        return match.group(1);
      }
    }
    return null;
  }

  String? _extractMessage(String query) {
    final patterns = [
      RegExp(r'(?:saying|message|text)\s+(.+)$'),
      RegExp(r'that\s+(.+)$'),
    ];
    for (final pattern in patterns) {
      final match = pattern.firstMatch(query);
      if (match != null) {
        return match.group(1);
      }
    }
    return null;
  }

  String? _extractTask(String query) {
    final patterns = [
      RegExp(r'(?:remind me|set reminder)(?:\s+to|\s+about)\s+(.+?)(?:\s+at|\s+on|\s+for|$)'),
    ];
    for (final pattern in patterns) {
      final match = pattern.firstMatch(query);
      if (match != null) {
        return match.group(1);
      }
    }
    return null;
  }

  String? _extractTime(String query) {
    final pattern = RegExp(r'(\d{1,2})(?::(\d{2}))?\s*(am|pm)?');
    final match = pattern.firstMatch(query);
    if (match != null) {
      return match.group(0);
    }
    return null;
  }

  String? _extractDestination(String query) {
    final patterns = [
      RegExp(r'(?:navigate to|directions to|go to)\s+(.+)$'),
    ];
    for (final pattern in patterns) {
      final match = pattern.firstMatch(query);
      if (match != null) {
        return match.group(1);
      }
    }
    return null;
  }

  String? _extractCity(String query) {
    final pattern = RegExp(r'(?:in|for|at)\s+(\w+)');
    final match = pattern.firstMatch(query);
    if (match != null) {
      return match.group(1);
    }
    return null;
  }

  Map<String, dynamic> _extractDeviceAction(String query) {
    final action = <String, dynamic>{};
    if (query.contains('flashlight')) {
      action['device'] = 'flashlight';
      action['state'] = query.contains('on') ? true : false;
    } else if (query.contains('bluetooth')) {
      action['device'] = 'bluetooth';
      action['state'] = query.contains('on') ? true : false;
    } else if (query.contains('wifi')) {
      action['device'] = 'wifi';
      action['state'] = query.contains('on') ? true : false;
    }
    return action;
  }
}