import 'dart:math';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../models/schedule.dart';

import '../service/format.dart';
import '../service/split_amount.dart';

import '../viewmodels/expense_viewmodel.dart';

List<String> settlementTexts = [];  // 공유용 텍스트는 외부에서 따로 관리

class SettlementPage extends StatelessWidget {
  final ScheduleModel schedule;
  const SettlementPage({Key? key, required this.schedule}) : super(key: key);

  List<Widget> calculate(ExpenseViewModel expenseViewModel, ColorScheme colorScheme) {
    settlementTexts.clear(); // 기존 공유용 텍스트 초기화

    final expenses = expenseViewModel.getExpensesBySchedule(schedule.id);

    // 1. 참여자별로 총 지출 계산
    Map<String, int> totalSpent = {for (var p in schedule.participants) p: 0};

    // 몫의 합이 항상 원금과 같도록 나머지까지 배분한다 (반올림/버림 오차 방지)
    for (var expense in expenses) {
      splitAmount(expense.amount, expense.included).forEach((person, share) {
        totalSpent[person] = (totalSpent[person] ?? 0) - share;
      });
      splitAmount(expense.amount, expense.paidBy).forEach((payer, share) {
        totalSpent[payer] = (totalSpent[payer] ?? 0) + share;
      });
    }

    // 2. Positive(더 낸 사람)과 Negative(덜 낸 사람) 나누기
    List<MapEntry<String, int>> positive = [];
    List<MapEntry<String, int>> negative = [];

    totalSpent.forEach((key, value) {
      if (value > 0) {
        positive.add(MapEntry(key, value));
      } else if (value < 0) {
        negative.add(MapEntry(key, -value));
      }
    });

    // 금액 순으로 정렬
    positive.sort((a, b) => b.value.compareTo(a.value));
    negative.sort((a, b) => b.value.compareTo(a.value));

    // 3. 최소 거래 계산
    List<Widget> settlementWidgets = [];

    int i = 0, j = 0;

    while (i < positive.length && j < negative.length) {
      int amount = min(positive[i].value, negative[j].value);

      // 공유용 텍스트
      settlementTexts.add('${negative[j].key} → ${positive[i].key} : ${formatCurrency(amount)}');

      positive[i] = MapEntry(positive[i].key, positive[i].value - amount);
      negative[j] = MapEntry(negative[j].key, negative[j].value - amount);

      // 화면 노출용 위젯
      settlementWidgets.add(
        ListTile(
          // leading: Icon(Icons.arrow_right),
          contentPadding: EdgeInsetsDirectional.only(start: 22.0, end: 12.0),
          title: Row(
            spacing: 6,
            children: [
              Text('${negative[j].key}'),
              Icon(Icons.arrow_right_alt, size: 26, color: colorScheme.onPrimaryFixedVariant),
              Text('${positive[i].key}'),
              Text(':'),
              Text(formatCurrency(amount))
            ]
          ),
        )
      );

      if (positive[i].value == 0) i++;
      if (negative[j].value == 0) j++;
    }

    return(settlementWidgets);
  }

  @override
  Widget build(BuildContext context) {
    final expenseViewModel = ExpenseViewModel();
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final List<Widget> settlements = calculate(expenseViewModel, colorScheme);

    return Scaffold(
      appBar: AppBar(
        title: Text('정산 결과'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: Icon(Icons.share),
              onPressed: () {
                final StringBuffer buffer = StringBuffer();
                buffer.writeln(schedule.title);
                buffer.writeln('여행 정산 결과');
                buffer.writeln('---------------------------------');
                buffer.writeln(settlementTexts.join('\n'));
                buffer.writeln('---------------------------------');

                SharePlus.instance.share(  // 공유 기능 호출
                  ShareParams(text: buffer.toString())
                );
              },
            ),
          ),
        ],
      ),
      body: Container(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: settlements.isEmpty ? MainAxisAlignment.center : MainAxisAlignment.start,
          children: [
            if (settlements.isEmpty)
              Center(
                child: Text('정산할 금액이 없습니다.', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 20)),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: settlements.length,
                  itemBuilder: (context, index) {
                    return Card(
                      color: colorScheme.onPrimary,
                      margin: EdgeInsets.symmetric(vertical: 7, horizontal: 14),
                      child: settlements[index]
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
