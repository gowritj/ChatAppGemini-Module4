import 'package:google_generative_ai/google_generative_ai.dart';

class AiService {
  
  static const String _apiKey = 'AIzaSyBTibmLkwNFIzciHvXqw0_4vC8w5NcZgzg';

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

      // 🔴 IMPORTANT: Sometimes response.text is null
      final text = response.text;

      if (text == null || text.trim().isEmpty) {
        return 'AI did not return any response.';
      }

      return text;
    } catch (e, stackTrace) {
      
      print('AI ERROR: $e');
      print(stackTrace);
      return 'AI Error: $e';
    }
  }
}
