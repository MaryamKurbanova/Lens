enum VibeStyle {
  grayRock,
  neutral,
  firm,
}

class ResponseArchitect {
  static String label(VibeStyle style) {
    switch (style) {
      case VibeStyle.grayRock:
        return 'Gray Rock';
      case VibeStyle.neutral:
        return 'Neutral';
      case VibeStyle.firm:
        return 'Firm';
    }
  }

  static String composeDraft(String analysis, VibeStyle style) {
    switch (style) {
      case VibeStyle.grayRock:
        return 'Noted. I will respond only to logistics moving forward.';
      case VibeStyle.neutral:
        return 'I hear your message. I am taking space now and will reply when I am ready.';
      case VibeStyle.firm:
        return 'This tone is not acceptable. I will continue only with respectful, factual communication.';
    }
  }
}
