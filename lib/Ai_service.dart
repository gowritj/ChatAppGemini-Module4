import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AiService {
  static String get _apiKey => dotenv.env['GEMINI_API_KEY'] ?? '';

  static final GenerativeModel _model = GenerativeModel(
    model: 'gemini-2.5-flash',
    apiKey: _apiKey,
  );

  static Future<String> getResponse(String prompt) async {
    try {
      if (prompt.trim().isEmpty) {
        return 'Please type something.';
      }

      final response = await _model.generateContent(
        [Content.text(prompt)],
      );

      final text = response.text;
      if (text == null || text.trim().isEmpty) {
        return 'AI did not return any response.';
      }

      return text;
    } catch (e) {
      return 'AI Error: $e';
    }
  }
}
