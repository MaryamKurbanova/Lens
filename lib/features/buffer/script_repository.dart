class ScriptRepository {
  static const Map<String, List<String>> scriptsByContext = {
    'Co-parenting': [
      'I will only respond to scheduling and logistics.',
      'Please send requests in writing. I will reply within 24 hours.',
      'I am not discussing personal topics. Keep this child-focused.',
    ],
    'Workplace': [
      'Thanks. Please email key details so I can track accurately.',
      'I am available during business hours for this topic.',
      'I am not able to continue this conversation in its current tone.',
    ],
    'General Boundaries': [
      'I hear you. My decision remains the same.',
      'I am not available for this conversation.',
      'I will revisit this when communication is respectful.',
    ],
  };
}
