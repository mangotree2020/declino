// Declino 기본 테스트

import 'package:flutter_test/flutter_test.dart';

import 'package:declino/main.dart';

void main() {
  testWidgets('Declino 앱 시작 테스트', (WidgetTester tester) async {
    // 앱 실행
    await tester.pumpWidget(const DeclinoApp());

    // Declino 타이틀 확인
    expect(find.text('Declino'), findsWidgets);
  });
}
