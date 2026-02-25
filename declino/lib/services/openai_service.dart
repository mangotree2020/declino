import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'llm_service.dart';
import '../core/prompt_builder.dart';

class OpenAIService implements LLMService {
  static const String _apiEndpoint = 'https://api.openai.com/v1/chat/completions';
  static const String _model = 'gpt-4o-mini';
  static const int _maxTokens = 1024;

  final String _apiKey;

  OpenAIService({String? apiKey}) : _apiKey = apiKey ?? dotenv.env['OPENAI_API_KEY'] ?? '';

  @override
  String get serviceName => 'OpenAI';

  @override
  Future<String> generateDraft(String emailContent, String mode) async {
    if (_apiKey.isEmpty) {
      throw Exception('OpenAI API Key가 설정되지 않았습니다. .env 파일을 확인하세요.');
    }

    final prompt = PromptBuilder.buildPrompt(emailContent, mode);

    try {
      final response = await http.post(
        Uri.parse(_apiEndpoint),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': _model,
          'max_tokens': _maxTokens,
          'messages': [
            {
              'role': 'user',
              'content': prompt,
            },
          ],
        }),
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () => throw Exception('API 요청 시간 초과 (15초)'),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final draft = json['choices'][0]['message']['content'] as String;
        return draft.trim();
      } else if (response.statusCode == 401) {
        throw Exception('OpenAI API Key가 유효하지 않습니다.');
      } else if (response.statusCode == 429) {
        throw Exception('API 요청 한도를 초과했습니다. 잠시 후 다시 시도하세요.');
      } else {
        throw Exception('OpenAI API 오류: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      rethrow;
    }
  }
}
