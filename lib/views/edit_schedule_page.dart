
import 'package:best_settlement_app/service/schedule_validator.dart';
import 'package:best_settlement_app/service/toast.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/schedule.dart';
import '../viewmodels/expense_viewmodel.dart';
import '../viewmodels/schedule_viewmodel.dart';

class EditSchedulePage extends StatefulWidget {
  final ScheduleModel schedule;

  const EditSchedulePage({Key? key, required this.schedule}) : super(key: key);

  @override
  _EditSchedulePageState createState() => _EditSchedulePageState();
}

class _EditSchedulePageState extends State<EditSchedulePage> {
  late ScheduleViewModel scheduleViewModel;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _participantController = TextEditingController();
  final List<String> _participants = [];
  final FocusNode _participantFocusNode = FocusNode();
  String? _participantsErrorText;

  @override
  void initState() {
    super.initState();
    scheduleViewModel = context.read<ScheduleViewModel>();
    _titleController.text = widget.schedule.title;
    _participants.addAll(widget.schedule.participants);
  }

  @override
  void dispose() {
    _participantFocusNode.dispose();
    _titleController.dispose();
    _participantController.dispose();
    super.dispose();
  }

  void _addParticipant() {
    final participant = _participantController.text.trim();

    if (_participants.contains(participant)) {
      // 같은 이름이 있으면 결제자 드롭다운 값이 중복되어 오류가 나므로 막는다
      ToastUtil.show("이미 추가된 참여자입니다.");
    } else if (participant.isNotEmpty) {
      setState(() {
        _participantsErrorText = null;
        _participants.add(participant);
        _participantController.clear();
      });
    } else {
      ToastUtil.show("참여자 이름을 입력해주세요.");
    }
    _participantFocusNode.requestFocus();
  }

  /// 결제자나 참여자로 지출 항목에 들어간 사람인지 확인.
  /// 이런 사람을 일정에서 빼면 항목 화면에서 선택값이 목록에 없어 오류가 난다.
  bool _isUsedInExpenses(String participant) {
    return context
        .read<ExpenseViewModel>()
        .getExpensesBySchedule(widget.schedule.id)
        .any((e) => e.paidBy.contains(participant) || e.included.contains(participant));
  }

  void _updateSchedule() async {
    final isFormValid = _formKey.currentState!.validate();
    final participantsError = ScheduleValidator.validateParticipants(_participants);

    setState(() {
      _participantsErrorText = participantsError;
    });

    if (isFormValid && participantsError == null) {
      widget.schedule.title = _titleController.text;
      widget.schedule.participants = _participants;

      await scheduleViewModel.updateSchedule(widget.schedule);

      Navigator.pop(context, true);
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
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('여행명', style: TextStyle(fontSize: 14, color: colorScheme.onSurfaceVariant, fontWeight: FontWeight.bold)),
                      TextFormField(
                        controller: _titleController,
                        decoration: InputDecoration(helperText: ' '),
                        validator: ScheduleValidator.validateTitle,
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('참여자', style: TextStyle(fontSize: 14, color: colorScheme.onSurfaceVariant, fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              decoration: InputDecoration(
                                hintText: '이름을 입력해주세요.',
                                hintStyle: TextStyle(fontSize: 12),
                                enabledBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(color: _participantsErrorText != null ? colorScheme.error : Colors.grey),
                                ),
                                focusedBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(
                                    color: _participantsErrorText != null ? colorScheme.error : colorScheme.primary,
                                    width: 2,
                                  ),
                                ),
                              ),
                              controller: _participantController,
                              focusNode: _participantFocusNode,
                              onSubmitted: (_) => _addParticipant(),
                              textInputAction: TextInputAction.done,
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.add),
                            iconSize: 36,
                            onPressed: _addParticipant,
                          ),
                        ],
                      ),
                      SizedBox(height: 5),
                      Wrap(
                        spacing: 6.0,
                        children: _participants.map((p) => InputChip(
                          label: Text(p),
                          onDeleted: () {
                            if (_isUsedInExpenses(p)) {
                              ToastUtil.show("지출 항목에 포함된 참여자는 삭제할 수 없습니다.");
                              return;
                            }
                            setState(() {
                              _participantsErrorText = null;
                              _participants.remove(p);
                            });
                          },
                        )).toList(),
                      ),
                      if (_participantsErrorText != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 0, top: 3.0),
                          child: Text(_participantsErrorText!, style: TextStyle(color: colorScheme.error, fontSize: 11)),
                        ),
                    ],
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
            onPressed: _updateSchedule,
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, 60),
              backgroundColor: colorScheme.primaryContainer,
              foregroundColor: colorScheme.onPrimaryContainer,
            ),
            child: Text('일정 수정', style: textTheme.labelLarge!.copyWith(color: colorScheme.onPrimary)),
          ),
        ),
      ],
    );
  }
}
