import 'package:flutter/foundation.dart';
import '../services/llm_service.dart';
import '../services/claude_service.dart';
import '../services/openai_service.dart';

class LLMProvider extends ChangeNotifier {
  late LLMService _service;

  // 기본값: Claude Service
  LLMProvider({LLMService? initialService})
      : _service = initialService ?? ClaudeService();

  LLMService get service => _service;

  void setClaudeService() {
    _service = ClaudeService();
    notifyListeners();
  }

  void setOpenAIService() {
    _service = OpenAIService();
    notifyListeners();
  }

  Future<String> generateDraft(String emailContent, String mode) async {
    return await _service.generateDraft(emailContent, mode);
  }

  String get currentServiceName => _service.serviceName;
}
