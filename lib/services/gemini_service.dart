import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import '../features/tasks/data/models/task_model.dart';

// ─── Using Groq API — 100% FREE, no credit card needed ──────────
// Get free key at: https://console.groq.com/keys
// Sign up → API Keys → Create Key → Copy (starts with gsk_...)

class GeminiService {
  static const String _apiKey = 'YOUR_GROQ_API_KEY';

  static const String _endpoint =
      'https://api.groq.com/openai/v1/chat/completions';

  final _uuid = const Uuid();

  Future<List<TaskModel>> extractTasksFromSpeech(String speechText) async {
    final today = DateTime.now();
    final prompt = '''
Extract tasks from this voice input and return ONLY a JSON array.
No markdown, no explanation, no code blocks. Pure JSON only.

Today = ${_fmt(today)}, tomorrow = ${_fmt(today.add(const Duration(days: 1)))}, next week = ${_fmt(today.add(const Duration(days: 7)))}.

Each task: {"title":"string","description":"string","dueDate":"YYYY-MM-DD or null"}

Voice input: "$speechText"
''';

    final response = await http.post(
      Uri.parse(_endpoint),
      headers: {
        'Content-Type' : 'application/json',
        'Authorization': 'Bearer $_apiKey',
      },
      body: jsonEncode({
        'model'      : 'llama-3.1-8b-instant',
        'messages'   : [
          {'role': 'user', 'content': prompt}
        ],
        'temperature': 0.1,
        'max_tokens' : 1024,
      }),
    );

    print('═══ AI Response ═══');
    print('Status : ${response.statusCode}');
    print('Body   : ${response.body}');
    print('═══════════════════');

    if (response.statusCode != 200) {
      throw Exception('AI Error ${response.statusCode}: ${response.body}');
    }

    final jsonBody = jsonDecode(response.body) as Map<String, dynamic>;
    final text     = jsonBody['choices'][0]['message']['content'] as String;

    String cleaned = text.trim()
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    final start = cleaned.indexOf('[');
    final end   = cleaned.lastIndexOf(']');
    if (start == -1 || end == -1) return [];
    cleaned = cleaned.substring(start, end + 1);

    final List<dynamic> list = jsonDecode(cleaned) as List<dynamic>;
    final now = DateTime.now();

    return list.map((item) {
      final map = item as Map<String, dynamic>;
      DateTime? due;
      final ds = map['dueDate']?.toString();
      if (ds != null && ds.isNotEmpty && ds != 'null') {
        try { due = DateTime.parse(ds); } catch (_) {}
      }
      return TaskModel(
        id:          _uuid.v4(),
        title:       (map['title'] as String?)?.trim() ?? 'Untitled',
        description: (map['description'] as String?)?.trim() ?? '',
        dueDate:     due,
        createdAt:   now,
        updatedAt:   now,
      );
    }).where((t) => t.title.isNotEmpty).toList();
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}