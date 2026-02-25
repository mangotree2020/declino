class PromptBuilder {
  static const String _systemPrompt = '''당신은 정중하고 전문적인 비즈니스 이메일 답장 작성 전문가입니다.
다음 지침을 따라 정중한 한국어 이메일 답장을 작성하세요:

1. 존댓글과 경어를 사용하여 정중함을 유지하세요.
2. 상대방을 존중하는 표현을 사용하세요.
3. 명확하고 간결한 표현을 사용하세요.
4. 최대 3-4 문장으로 작성하세요.
5. 감정적이지 않고 객관적으로 유지하세요.''';

  static String buildRejectPrompt(String emailContent) {
    return '''$_systemPrompt

거절 모드: 요청을 정중하고 명확하게 거절하되 관계를 해치지 않는 답장을 작성하세요.
거절의 이유를 간단히 설명하고, 향후 협력 가능성을 긍정적으로 표현하세요.

공유받은 이메일:
$emailContent

답장 작성:''';
  }

  static String buildThankYouPrompt(String emailContent) {
    return '''$_systemPrompt

감사 모드: 제안이나 호의에 진심으로 감사하며 협력 의지를 표현하는 답장을 작성하세요.
상대방의 배려를 충분히 인정하고, 긍정적인 기대감을 나타내세요.

공유받은 이메일:
$emailContent

답장 작성:''';
  }

  static String buildHoldPrompt(String emailContent) {
    return '''$_systemPrompt

보류 모드: 현재 검토 중임을 밝히고 조속히 회신하겠다는 내용의 정중한 답장을 작성하세요.
검토 기간을 명시하지 않으면서도 신속하게 대응할 것을 암시하세요.

공유받은 이메일:
$emailContent

답장 작성:''';
  }

  static String buildPrompt(String emailContent, String mode) {
    switch (mode) {
      case '거절':
        return buildRejectPrompt(emailContent);
      case '감사':
        return buildThankYouPrompt(emailContent);
      case '보류':
        return buildHoldPrompt(emailContent);
      default:
        return buildThankYouPrompt(emailContent);
    }
  }
}
