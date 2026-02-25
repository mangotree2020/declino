import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'llm_service.dart';
import '../core/prompt_builder.dart';

class ClaudeService implements LLMService {
  static const String _apiEndpoint = 'https://api.anthropic.com/v1/messages';
  static const String _model = 'claude-sonnet-4-5';
  static const int _maxTokens = 1024;

  final String _apiKey;

  ClaudeService({String? apiKey}) : _apiKey = apiKey ?? dotenv.env['CLAUDE_API_KEY'] ?? '';

  @override
  String get serviceName => 'Claude';

  @override
  Future<String> generateDraft(String emailContent, String mode) async {
    if (_apiKey.isEmpty) {
      throw Exception('Claude API Key가 설정되지 않았습니다. .env 파일을 확인하세요.');
    }

    final prompt = PromptBuilder.buildPrompt(emailContent, mode);

    try {
      final response = await http.post(
        Uri.parse(_apiEndpoint),
        headers: {
          'x-api-key': _apiKey,
          'anthropic-version': '2023-06-01',
          'content-type': 'application/json',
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
        final draft = json['content'][0]['text'] as String;
        return draft.trim();
      } else if (response.statusCode == 401) {
        throw Exception('Claude API Key가 유효하지 않습니다.');
      } else if (response.statusCode == 429) {
        throw Exception('API 요청 한도를 초과했습니다. 잠시 후 다시 시도하세요.');
      } else {
        throw Exception('Claude API 오류: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      rethrow;
    }
  }
}
