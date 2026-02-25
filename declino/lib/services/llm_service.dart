abstract class LLMService {
  /// 이메일 본문과 모드를 입력받아 답장 초안을 생성합니다.
  ///
  /// [emailContent] - 답장이 필요한 이메일 내용
  /// [mode] - 답장 모드 ('거절', '감사', '보류')
  ///
  /// 반환값: 생성된 답장 초안
  Future<String> generateDraft(String emailContent, String mode);

  /// 서비스 이름을 반환합니다.
  String get serviceName;
}
