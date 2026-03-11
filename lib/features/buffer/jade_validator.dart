class JadeValidator {
  static const _signals = [
    'because',
    'you need to understand',
    'let me explain',
    'i promise',
    'but',
    'after everything i did',
  ];

  static JadeResult validate(String draft) {
    final normalized = draft.toLowerCase();
    final hits = _signals.where(normalized.contains).length;
    if (hits >= 3) {
      return const JadeResult(
        level: JadeRisk.high,
        message: 'High JADE risk. Shorten and return to a clear boundary statement.',
      );
    }
    if (hits >= 1) {
      return const JadeResult(
        level: JadeRisk.medium,
        message: 'Moderate JADE risk. Reduce explaining and keep your response concise.',
      );
    }
    return const JadeResult(
      level: JadeRisk.low,
      message: 'Low JADE risk. Draft appears boundary-led and concise.',
    );
  }
}

enum JadeRisk { low, medium, high }

class JadeResult {
  const JadeResult({required this.level, required this.message});

  final JadeRisk level;
  final String message;
}
