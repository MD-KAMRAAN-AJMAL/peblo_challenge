import 'package:flutter/services.dart';

/// Service abstraction for triggering system haptics feedback.
class HapticService {
  HapticService._();

  /// Vibration feedback for mistakes or errors.
  static Future<void> vibrate() async {
    await HapticFeedback.vibrate();
  }

  /// Light impact tap feedback for key CTA button taps.
  static Future<void> lightImpact() async {
    await HapticFeedback.lightImpact();
  }

  /// Medium impact feedback for success transitions.
  static Future<void> mediumImpact() async {
    await HapticFeedback.mediumImpact();
  }
}
