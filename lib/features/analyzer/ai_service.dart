import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import 'response_architect.dart';

class AiService {
  Future<String> analyzeRawText({
    required String rawText,
    required String relationshipContext,
    required VibeStyle vibe,
  }) async {
    final baseUrl = dotenv.env['AI_BASE_URL'] ?? '';
    final apiKey = dotenv.env['GEMINI_API_KEY'] ?? dotenv.env['GPT4O_API_KEY'] ?? '';

    if (baseUrl.isEmpty || apiKey.isEmpty) {
      return _fallbackAnalysis(rawText, relationshipContext);
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/analyze'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'text': rawText,
          'context': relationshipContext,
          'vibe': ResponseArchitect.label(vibe),
        }),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        return (decoded['analysis'] as String?) ?? _fallbackAnalysis(rawText, relationshipContext);
      }
    } catch (_) {
      // Silent fallback keeps UX calm when network fails.
    }

    return _fallbackAnalysis(rawText, relationshipContext);
  }

  String _fallbackAnalysis(String text, String context) {
    final lower = text.toLowerCase();
    if (lower.contains('too sensitive') || lower.contains('never happened')) {
      return 'Likely #Gaslighting. The message reframes your emotional response as the issue and challenges your reality in $context dynamics.';
    }
    if (lower.contains('after all i') || lower.contains('you owe me')) {
      return 'Likely #GuiltTripping. The wording uses debt framing to force compliance rather than mutual respect.';
    }
    return 'Possible #Deflection and #Control language detected. Save this interaction in the Vault to compare pattern frequency over time.';
  }
}
