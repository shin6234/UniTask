import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unitask/main.dart';

Future<void> _pumpApp(
  WidgetTester tester, {
  List<Map<String, dynamic>> assignments = const [],
  List<Map<String, dynamic>> exams = const [],
}) async {
  SharedPreferences.setMockInitialValues({
    'unitask_assignments_v1': jsonEncode(assignments),
    'unitask_schedules_v1': jsonEncode([]),
    'unitask_exams_v1': jsonEncode(exams),
  });

  await tester.pumpWidget(const UniTaskApp());
  await tester.pumpAndSettle();
}

Map<String, dynamic> _assignment(String title, DateTime date) => {
      'id': 'assignment-$title',
      'title': title,
      'subject': '웹프로그래밍',
      'dueDate': date.toIso8601String(),
      'description': '',
      'isCompleted': false,
      'completedAt': null,
    };

Map<String, dynamic> _exam(String title, DateTime date) => {
      'id': 'exam-$title',
      'title': title,
      'subject': '웹프로그래밍',
      'date': date.toIso8601String(),
      'startMinutes': 540,
      'endMinutes': 600,
      'description': '',
      'isCompleted': false,
    };

Future<void> _openSchedule(WidgetTester tester) async {
  final navigationBar = find.byType(NavigationBar);
  final scheduleTab = find.descendant(
    of: navigationBar,
    matching: find.text('일정'),
  );

  await tester.tap(scheduleTab);
  await tester.pumpAndSettle();
}

Future<void> _expectScheduleItem(
  WidgetTester tester,
  String title,
) async {
  expect(
    find.text(title, skipOffstage: false),
    findsOneWidget,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('하단 네비게이션의 네 화면으로 이동할 수 있다', (tester) async {
    await _pumpApp(tester);

    final navigationBar = find.byType(NavigationBar);
    expect(navigationBar, findsOneWidget);
    expect(
      find.descendant(
        of: navigationBar,
        matching: find.byType(NavigationDestination),
      ),
      findsNWidgets(4),
    );

    const destinations = <(String, int)>[
      ('일정', 0),
      ('홈', 1),
      ('과제', 2),
      ('시험', 3),
    ];

    for (final destination in destinations) {
      final label = find.descendant(
        of: navigationBar,
        matching: find.text(destination.$1),
      );

      expect(label, findsOneWidget);
      await tester.tap(label);
      await tester.pumpAndSettle();

      expect(
        tester.widget<NavigationBar>(navigationBar).selectedIndex,
        destination.$2,
      );
    }
  });

  testWidgets('오늘 마감 과제와 오늘 시험이 일정 화면에 자동 표시된다',
      (tester) async {
    final today = DateTime.now();
    final date = DateTime(today.year, today.month, today.day);

    await _pumpApp(
      tester,
      assignments: [_assignment('오늘 제출 과제 테스트', date)],
      exams: [_exam('오늘 시험 테스트', date)],
    );

    await _openSchedule(tester);

    await _expectScheduleItem(tester, '오늘 제출 과제 테스트');
    await _expectScheduleItem(tester, '오늘 시험 테스트');
  });

  testWidgets('다른 날짜에 등록된 과제와 시험도 해당 주간 일정에 표시된다',
      (tester) async {
    final today = DateTime.now();
    final anotherDate = DateTime(today.year, today.month, today.day)
        .add(const Duration(days: 2));

    await _pumpApp(
      tester,
      assignments: [_assignment('다른 날짜 과제 테스트', anotherDate)],
      exams: [_exam('다른 날짜 시험 테스트', anotherDate)],
    );

    await _openSchedule(tester);

    await _expectScheduleItem(tester, '다른 날짜 과제 테스트');
    await _expectScheduleItem(tester, '다른 날짜 시험 테스트');
  });

  testWidgets('새 입력으로 다른 날짜 과제와 시험이 주간 일정에 표시된다',
      (tester) async {
    final today = DateTime.now();
    final anotherDate = DateTime(today.year, today.month, today.day)
        .add(const Duration(days: 4));

    await _pumpApp(
      tester,
      assignments: [_assignment('재검사 과제 테스트', anotherDate)],
      exams: [_exam('재검사 시험 테스트', anotherDate)],
    );

    await _openSchedule(tester);

    await _expectScheduleItem(tester, '재검사 과제 테스트');
    await _expectScheduleItem(tester, '재검사 시험 테스트');
  });
}
