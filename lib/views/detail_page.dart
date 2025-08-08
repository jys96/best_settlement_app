import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/schedule.dart';

import '../service/format.dart';
import '../service/toast.dart';

import '../viewmodels/schedule_viewmodel.dart';
import '../viewmodels/expense_viewmodel.dart';

import 'add_expense_page.dart';
import 'settlement_page.dart';
import 'edit_schedule_page.dart';
import 'edit_expense_page.dart';

class DetailPage extends StatefulWidget {
  final ScheduleModel schedule;
  const DetailPage({Key? key, required this.schedule}) : super(key: key);

  @override
  _DetailPageState createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late ExpenseViewModel expenseViewModel;
  late ScheduleViewModel scheduleViewModel;

  List<Map<String, dynamic>> expenses = [];

  /// 지출 항목 추가 이벤트
  void _addExpense(Map<String, dynamic> expense) {
    final lastOrder = expenses.isNotEmpty ? expenses.last['order'] : 0;

    expense['order'] = lastOrder + 1;
    expense['scheduleId'] = widget.schedule.id;

    int totalExpense = widget.schedule.totalExpense.toInt();
    int amount = expense['amount'] as int;

    final newTotalExpense = totalExpense + amount;
    widget.schedule.totalExpense = newTotalExpense;

    setState(() {
      expenseViewModel.transAddExpense(expense);

      scheduleViewModel.updateSchedule(widget.schedule);

      ToastUtil.show('항목이 추가되었습니다.');
    });
  }

  /// 지출 항목 수정 이벤트
  void _editExpense(Map<String, dynamic> oldExpense, Map<String, dynamic> newExpense) {
    final oldAmount = oldExpense['amount'] as int;
    final newAmount = newExpense['amount'] as int;

    final difference = newAmount - oldAmount;

    widget.schedule.totalExpense += difference;

    setState(() {
      expenseViewModel.updateExpense(newExpense);
      scheduleViewModel.updateSchedule(widget.schedule);
      ToastUtil.show('항목이 수정되었습니다.');
    });
  }

  /// 지출 항목 삭제 이벤트
  void _deleteExpense(String scheduleId, String expenseId) {
    final schedule = scheduleViewModel.getScheduleById(scheduleId).first;
    final expense = expenseViewModel.getExpenseById(expenseId).first;

    final totalExpense = schedule.totalExpense.toInt() - expense.amount.toInt();
    schedule.totalExpense = totalExpense;

    setState(() {
      expenseViewModel.deleteExpenseById(expenseId);
      scheduleViewModel.updateSchedule(schedule);

      expenseViewModel.reorderExpensesAfterDeletion(scheduleId);
    });
  }

  @override
  void initState() {
    super.initState();

    scheduleViewModel = context.read<ScheduleViewModel>();
    expenseViewModel = context.read<ExpenseViewModel>();
    // Hive 박스 오픈 및 초기 데이터 로드
    scheduleViewModel.openBox();
    expenseViewModel.openBox();
  }

  @override
  Widget build(BuildContext context) {
    final scheduleId = widget.schedule.id;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    expenses = expenseViewModel.getExpensesBySchedule(scheduleId).map((e) => e.toJson()).toList();

    return Scaffold(
      appBar: AppBar(
        title: Stack(
          alignment: Alignment.center,
          children: [
            Text(widget.schedule.title),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Opacity(
                  opacity: 0,
                  child: Text(widget.schedule.title),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, size: 22),
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.only(left: 30),
                  tooltip: '일정 수정',
                  onPressed: () async {
                    final updated = await showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (context) => FractionallySizedBox(
                        heightFactor: 0.9,
                        child: EditSchedulePage(schedule: widget.schedule),
                      ),
                    );
                    if (updated == true) {
                      setState(() {});
                      ToastUtil.show('일정이 수정되었습니다.');
                    }
                  },
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(Icons.request_page_outlined),
              tooltip: '정산 내역 보기',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SettlementPage(schedule: widget.schedule),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: EdgeInsets.fromLTRB(0, 16, 0, 20),
            child: Column(
              children: [
                Text(
                  "총 사용 금액: ${formatCurrency(widget.schedule.totalExpense)}",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text(
                  "참여자: ${widget.schedule.participants.join(', ')}",
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          Divider(),
          SizedBox(height: 10),
          Consumer<ExpenseViewModel>(
            builder: (context, vm, child) {
              if (expenses.isEmpty) {
                return const Center(child: Text('저장된 지출 항목이 없습니다.'));
              }

              return Expanded(
                child: ListView.builder(
                  itemCount: expenses.length,
                  itemBuilder: (context, index) {
                    final expense = expenses[index];
                    final expenseId = expense['id'];

                    return Dismissible(
                      key: ValueKey(expenseId),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        color: Colors.red,
                        child: Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (direction) {
                        _deleteExpense(scheduleId, expenseId);
                      },
                      child: Card(
                        color: colorScheme.onPrimary,
                        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                        child: ListTile(
                          onTap: () async {
                            await showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              builder: (context) => FractionallySizedBox(
                                heightFactor: 0.9,
                                child: EditExpensePage(
                                  expense: expense,
                                  allParticipants: widget.schedule.participants,
                                  onEditExpense: _editExpense,
                                ),
                              ),
                            );
                          },
                          title: Text(expense['title']),
                          subtitle: Text('금액: ${formatCurrency(expense['amount'])}'),
                          trailing: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('결제: ${expense['paidBy'].join(", ")}'),
                              Text('참여: ${expense['included'].join(", ")}'),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ]
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (context) => FractionallySizedBox(
              heightFactor: 0.9,
              child: AddExpensePage(
                participants: widget.schedule.participants,
                onAddExpense: _addExpense,
              )
            ),
          );
        },
        child: Icon(Icons.format_list_bulleted_add, size: 34),
      ),
    );
  }
}
