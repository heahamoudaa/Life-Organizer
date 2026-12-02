import 'dart:convert';
import 'package:http/http.dart' as http;

class AiResult {
  const AiResult(this.category, this.cleanedText);
  final String category;
  final String cleanedText;
}

class AiService {
  // Set this to your deployed Supabase Edge Function URL using --dart-define.
  static const endpoint = String.fromEnvironment('AI_FUNCTION_URL');

  Future<AiResult> organize(String text) async {
    if (endpoint.isEmpty) return AiResult(_basicCategory(text), text.trim());
    final response = await http.post(
      Uri.parse(endpoint),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'text': text}),
    ).timeout(const Duration(seconds: 25));
    if (response.statusCode != 200) {
      throw Exception('AI service error (${response.statusCode})');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return AiResult(
      (data['category'] as String?) ?? 'idea',
      (data['cleanedText'] as String?) ?? text.trim(),
    );
  }

  String _basicCategory(String text) {
    final t = text.toLowerCase();
    if (t.contains('عادة') || t.contains('يومي') || t.contains('كل يوم')) return 'habit';
    if (t.contains('اجتماع') || t.contains('موعد') || t.contains('الساعة')) return 'task';
    if (t.contains('تحدي')) return 'challenge';
    if (t.contains('أبطل') || t.contains('اتخلص') || t.contains('أقلل')) return 'quit_habit';
    return 'idea';
  }
}
