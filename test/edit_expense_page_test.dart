import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:best_settlement_app/views/edit_expense_page.dart';

void main() {
  const participants = ['a', 'b', 'c', 'd', 'e'];

  Future<Map<String, dynamic>?> submitEdit(
    WidgetTester tester,
    Future<void> Function() interact,
  ) async {
    Map<String, dynamic>? submitted;

    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => ElevatedButton(
          child: const Text('open'),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Scaffold(
                body: EditExpensePage(
                  expense: {
                    'id': 'x1',
                    'scheduleId': 's1',
                    'order': 2,
                    'title': '숙박',
                    'amount': 455000,
                    'paidBy': List<String>.from(participants),
                    'included': List<String>.from(participants),
                  },
                  allParticipants: participants,
                  onEditExpense: (_, updated) => submitted = updated,
                ),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await interact();

    await tester.tap(find.text('수정'));
    await tester.pumpAndSettle();
    return submitted;
  }

  testWidgets('제목만 바꿔도 결제자 여러 명이 그대로 유지된다', (tester) async {
    final updated = await submitEdit(tester, () async {
      await tester.enterText(find.widgetWithText(TextFormField, '숙박'), '숙소');
    });

    expect(updated, isNotNull);
    expect(updated!['title'], '숙소');
    expect(updated['paidBy'], participants);
  });

  testWidgets('결제자를 모두 해제하면 저장되지 않고 에러를 보여준다', (tester) async {
    final updated = await submitEdit(tester, () async {
      // 결제자 칩이 참여자 칩보다 먼저 그려진다
      for (final p in participants) {
        await tester.tap(find.widgetWithText(ChoiceChip, p).first);
        await tester.pump();
      }
    });

    expect(updated, isNull);
    expect(find.text('결제자를 1명 이상 선택해주세요.'), findsOneWidget);
  });
}
