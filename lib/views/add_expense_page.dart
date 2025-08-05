import 'package:best_settlement_app/service/expense_validator.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class AddExpensePage extends StatefulWidget {
  final List<String> participants;
  final Function(Map<String, dynamic>) onAddExpense;

  const AddExpensePage({
    Key? key,
    required this.participants,
    required this.onAddExpense,
  }) : super(key: key);

  @override
  _AddExpensePageState createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final List<String> _selectedParticipants = [];

  String? _selectedPayer;
  String? _payerErrorText;
  String? _participantsErrorText;
  bool _isSubmitted = false;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submitExpense() {
    /// 유효성 검사
    final isFormValid = _formKey.currentState!.validate();
    final payerError = ExpenseValidator.validatePayer(_selectedPayer);
    final participantsError = ExpenseValidator.validateParticipants(_selectedParticipants);

    setState(() {
      _isSubmitted = true;
      _payerErrorText = payerError;
      _participantsErrorText = participantsError;
    });

    if (isFormValid && payerError == null && participantsError == null) {
      final uuid = Uuid();
      final newExpense = {
        "id": uuid.v4(),
        "title": _titleController.text,
        "amount": int.parse(_amountController.text),
        "paidBy": [_selectedPayer],
        "included": _selectedParticipants,
      };

      widget.onAddExpense(newExpense);
      Navigator.pop(context);
    }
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
              autovalidateMode: _isSubmitted ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
              child: Column(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('항목명', style: TextStyle(fontSize: 14, color: colorScheme.onSurfaceVariant, fontWeight: FontWeight.bold)),
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(helperText: ' '),
                      validator: ExpenseValidator.validateTitle,
                    ),
                  ]
                ),
                SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('금액', style: TextStyle(fontSize: 14, color: colorScheme.onSurfaceVariant, fontWeight: FontWeight.bold)),
                    TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(helperText: ' '),
                      validator: ExpenseValidator.validateAmount,
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('결제자', style: TextStyle(fontSize: 14, color: colorScheme.onSurfaceVariant, fontWeight: FontWeight.bold)),
                    DropdownButton<String>(
                      value: _selectedPayer,
                      hint: Text('결제자를 선택하세요', style: TextStyle(fontSize: 12)),
                      isExpanded: true,
                      underline: Container(
                        height: 1,
                        color: _payerErrorText != null ? colorScheme.error : Colors.grey,
                      ),
                      items: widget.participants.map((p) => DropdownMenuItem<String>(value: p, child: Text(p))).toList(),
                      onChanged: (value) => setState(() {
                        _payerErrorText = null;
                        _selectedPayer = value;
                      }),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('참여자', style: TextStyle(fontSize: 14, color: colorScheme.onSurfaceVariant, fontWeight: FontWeight.bold)),
                    SizedBox(height: 6),
                    Wrap(
                      spacing: 7.0,
                      children: widget.participants.map((p) {
                        return FilterChip(
                          label: Text(p),
                          selected: _selectedParticipants.contains(p),
                          onSelected: (selected) {
                            setState(() {
                              _participantsErrorText = null;
                              if (selected) _selectedParticipants.add(p);
                              else _selectedParticipants.remove(p);
                            });
                          },
                        );
                      }).toList(),
                    ),
                    Visibility(
                      visible: _participantsErrorText != null,
                      maintainState: true,
                      maintainAnimation: true,
                      maintainSize: true,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 2.0, top: 3.0),
                        child: Text(_participantsErrorText ?? "", style: TextStyle(color: colorScheme.error, fontSize: 12)),
                      ),
                    )
                  ],
                ),
              ],
            ),
            )
          ),
        ),
        AnimatedPadding(
          duration: const Duration(milliseconds: 0),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 20),
          child: ElevatedButton(
            onPressed: _submitExpense,
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, 60),
              backgroundColor: colorScheme.primaryContainer,
              foregroundColor: colorScheme.onPrimaryContainer,
            ),
            child: Text('항목 추가', style: textTheme.labelLarge!.copyWith(color: colorScheme.onPrimary)),
          ),
        )
      ]
    );
  }
}