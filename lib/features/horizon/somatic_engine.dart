import 'package:flutter/services.dart';

class SomaticEngine {
  Future<void> runBoxBreathingPulse() async {
    // Soft pulse pattern to guide inhale/hold/exhale/hold.
    for (var i = 0; i < 4; i++) {
      await HapticFeedback.lightImpact();
      await Future<void>.delayed(const Duration(milliseconds: 550));
      await HapticFeedback.selectionClick();
      await Future<void>.delayed(const Duration(milliseconds: 550));
    }
  }
}
