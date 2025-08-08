import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../models/expense.dart';

class ExpenseViewModel extends ChangeNotifier {
  static const String boxName = 'expenses';

  List<ExpenseModel> _expenses = [];
  List<ExpenseModel> get expenses => _expenses;

  final Box<ExpenseModel> _box = Hive.box<ExpenseModel>(boxName);

  // 데이터 로드
  void loadExpenses() {
    _expenses = _box.values.toList();
    notifyListeners();
  }

  // Hive 박스 오픈
  Future<void> openBox() async {
    await Hive.openBox<ExpenseModel>(boxName);
    loadExpenses();
  }

  // 전체 데이터 확인 (print 이용)
  @override
  String toString() {
    return 'ExpenseViewModel(expenses: $_expenses)';
  }

  // 특정 schedule의 expense 목록 조회
  List<ExpenseModel> getExpensesBySchedule(String scheduleId) {
    return _box.values
        .where((e) => e.scheduleId == scheduleId)
        .toList();
  }

  // id를 이용하여 expense 조회
  List<ExpenseModel> getExpenseById(String expenseId) {
    return _box.values.where((e) => e.id == expenseId).toList();
  }

  // id를 이용하여 expense key 조회
  int getExpenseKeyById(String expenseId) {
    return _box.keys.firstWhere((key) => _box.get(key)?.id == expenseId);
  }

  // 데이터 추가
  Future<void> addExpense(ExpenseModel expense) async {
    await _box.add(expense);
    loadExpenses();
  }

  // 모델 타입으로 변환 후 데이터 추가
  Future<void> transAddExpense(expense) async {
    final transExpense = ExpenseModel.fromJson(expense);
    addExpense(transExpense);
  }
  
  // 데이터 수정
  Future<void> updateExpense(expense) async {
    final expenseId = expense['id'];
    final transExpense = ExpenseModel.fromJson(expense);
    final key = getExpenseKeyById(expenseId);

    await _box.put(key, transExpense);

    loadExpenses();
  }

  // 데이터 삭제
  Future<void> deleteExpenseById(String expenseId) async {
    final key = getExpenseKeyById(expenseId);
    await _box.delete(key);
    // await reorderExpensesAfterDeletion(scheduleId);
    loadExpenses();
  }

  // 모든 expense를 order 순서대로 다시 재정렬하는 로직
  Future<void> reorderExpensesAfterDeletion(String scheduleId) async {
    final List<ExpenseModel> expenses = getExpensesBySchedule(scheduleId);

    expenses.sort((a, b) => a.order.compareTo(b.order));

    for (int i = 0; i < expenses.length; i++) {
      ExpenseModel expense = expenses[i];

      if (expense.order != i) {
        ExpenseModel updated = ExpenseModel(
          id: expense.id,
          title: expense.title,
          amount: expense.amount,
          paidBy: expense.paidBy,
          included: expense.included,
          order: i,
          scheduleId: expense.scheduleId,
        );

        final key = _box.keyAt(_box.values.toList().indexOf(expense));
        await _box.put(key, updated);
      }
    }
  }

  // 초기화 (모든 데이터 삭제)
  Future<void> clearExpenses() async {
    await _box.clear();
    loadExpenses();
  }

  void printExpenses(scheduleId) {
    final expenses = getExpensesBySchedule(scheduleId);

    for (var expense in expenses) {
      print(expense);
    }
  }
}
