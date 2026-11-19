import 'package:flutter_test/flutter_test.dart';
import 'package:unitask/main.dart';

void main() {
  testWidgets('홈 화면에 UniTask 핵심 영역이 표시된다', (tester) async {
    await tester.pumpWidget(const UniTaskApp());

    expect(find.text('UniTask'), findsOneWidget);
    expect(find.text('오늘의 일정'), findsOneWidget);
    expect(find.text('마감 임박 과제'), findsOneWidget);
    expect(find.text('시험까지 남은 기간'), findsOneWidget);
  });

  testWidgets('하단 과제 탭을 누르면 과제 관리 화면으로 이동한다',
      (tester) async {
    await tester.pumpWidget(const UniTaskApp());

    await tester.tap(find.text('과제'));
    await tester.pumpAndSettle();

    expect(find.text('과제 관리'), findsOneWidget);
    expect(find.text('앱 프로그래밍 기획서'), findsOneWidget);
  });

  testWidgets('일정 화면에서 주간 구간 선택 컨트롤을 표시한다',
      (tester) async {
    await tester.pumpWidget(const UniTaskApp());

    await tester.tap(find.text('일정'));
    await tester.pumpAndSettle();

    expect(find.text('전체 일정'), findsOneWidget);
    expect(find.text('오늘부터 7일'), findsOneWidget);
    expect(find.text('다음 7일'), findsOneWidget);
  });
}
