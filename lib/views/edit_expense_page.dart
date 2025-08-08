import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // 숫자 입력 제한을 위해 필요

import '../service/expense_validator.dart';

class EditExpensePage extends StatefulWidget {
  final Map<String, dynamic> expense;
  final List<String> allParticipants;
  final Function(Map<String, dynamic>, Map<String, dynamic>) onEditExpense;

  const EditExpensePage({
    Key? key,
    required this.expense,
    required this.allParticipants,
    required this.onEditExpense,
  }) : super(key: key);

  @override
  _EditExpensePageState createState() => _EditExpensePageState();
}

class _EditExpensePageState extends State<EditExpensePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  late List<String> _selectedParticipants;
  // late TextEditingController _dateController;
  late String _paidBy;
  late String? _payerErrorText;
  late String? _participantsErrorText;
  late bool _isSubmitted = false;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submitForm() {
    /// 유효성 검사
    final isFormValid = _formKey.currentState!.validate();
    final payerError = ExpenseValidator.validatePayer(_paidBy);
    final participantsError = ExpenseValidator.validateParticipants(_selectedParticipants);

    setState(() {
      _isSubmitted = true;
      _payerErrorText = payerError;
      _participantsErrorText = participantsError;
    });

    if (isFormValid && payerError == null && participantsError == null) {
      final updatedExpense = {
        "id": widget.expense['id'],
        "scheduleId": widget.expense['scheduleId'],
        "order": widget.expense['order'],
        // 아래부터는 수정가능 필드
        "title": _titleController.text,
        "amount": int.parse(_amountController.text),
        "paidBy": [_paidBy],
        "included": _selectedParticipants,
        // timestamp: widget.expense.timestamp, // 기존 timestamp 유지 또는 현재 시간으로 업데이트
      };

      widget.onEditExpense(widget.expense, updatedExpense);
      Navigator.pop(context); // 모달 닫기
    }
  }

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.expense['title']);
    _amountController = TextEditingController(text: widget.expense['amount'].toString());
    // _dateController = TextEditingController(text: widget.expense['timestamp']);
    _paidBy = widget.expense['paidBy'].isNotEmpty ? widget.expense['paidBy'].first : widget.allParticipants.first;
    _selectedParticipants = List<String>.from(widget.expense['included']);
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  TextFormField(  // 항목명
                    controller: _titleController,
                    decoration: InputDecoration(labelText: '항목명'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return '항목명을 입력하세요.';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16),
                  TextFormField(  // 금액
                    controller: _amountController,
                    decoration: InputDecoration(
                      labelText: '금액',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return '금액을 입력하세요.';
                      }
                      if (int.tryParse(value) == null) {
                        return '유효한 값을 입력하세요.';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16),
                  Column( // 결제자
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('결제자', style: TextStyle(fontSize: 16, color: colorScheme.onSurfaceVariant)),
                      DropdownButtonFormField<String>(
                        value: _paidBy,
                        hint: Text('결제자를 선택하세요'),
                        isExpanded: true,
                        items: widget.allParticipants.map((String participant) {
                          return DropdownMenuItem<String>(
                            value: participant,
                            child: Text(participant),
                          );
                        }).toList(),
                        onChanged: (String? value) {
                          setState(() {
                            _paidBy = value!;
                          });
                        },
                      ),
                    ]
                  ),
                  SizedBox(height: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('참여자', style: TextStyle(fontSize: 16, color: colorScheme.onSurfaceVariant)),
                      SizedBox(height: 6),
                      Wrap(
                        spacing: 8.0,
                        children: widget.allParticipants.map((participant) {
                          return ChoiceChip(
                            label: Text(participant),
                            selected: _selectedParticipants.contains(participant),
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _selectedParticipants.add(participant);
                                } else {
                                  _selectedParticipants.remove(participant);
                                }
                              });
                            },
                          );
                        }).toList(),
                      )
                    ]
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            top: 20
          ),
          child: ElevatedButton(
            onPressed: _submitForm,
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, 60),
              backgroundColor: colorScheme.primaryContainer,
              foregroundColor: colorScheme.onPrimaryContainer,
            ),
            child: Text('수정', style: textTheme.labelLarge!.copyWith(color: colorScheme.onPrimary)),
          ),
        ),
      ],
    );
  }
}