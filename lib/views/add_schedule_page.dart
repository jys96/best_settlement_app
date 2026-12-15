import 'package:best_settlement_app/service/schedule_validator.dart';
import 'package:best_settlement_app/service/toast.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/schedule.dart';
import '../viewmodels/schedule_viewmodel.dart';
import 'detail_page.dart';

class AddSchedulePage extends StatefulWidget {
  const AddSchedulePage({Key? key}) : super(key: key);

  @override
  _AddSchedulePageState createState() => _AddSchedulePageState();
}

class _AddSchedulePageState extends State<AddSchedulePage> {
  late ScheduleViewModel scheduleViewModel;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _participantController = TextEditingController();
  final List<String> _participants = [];
  final FocusNode _participantFocusNode = FocusNode();
  String? _participantsErrorText; // 참여자 필드의 오류 메시지를 저장할 상태 변수

  @override
  void initState() {
    super.initState();
    scheduleViewModel = context.read<ScheduleViewModel>();
    scheduleViewModel.openBox();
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
    } else if (participant.isNotEmpty) { // 참여자가 추가되면 오류 메시지를 초기화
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

  void _createSchedule() async {
    /// 유효성 검사
    final isFormValid = _formKey.currentState!.validate();
    final participantsError = ScheduleValidator.validateParticipants(_participants);

    setState(() {
      _participantsErrorText = participantsError;
    });

    // 모든 필드가 유효하면 일정 생성
    if (isFormValid && participantsError == null) {
      final uuid = Uuid();
      final newSchedule = ScheduleModel(
        id: uuid.v4(),
        title: _titleController.text,
        totalExpense: 0,
        date: '-',
        participants: _participants,
      );
      await scheduleViewModel.addSchedule(newSchedule);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => DetailPage(schedule: newSchedule),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('새 일정 생성'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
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
              Spacer(),
              ElevatedButton(
                onPressed: _createSchedule,
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 60),
                  backgroundColor: colorScheme.primaryContainer,
                  foregroundColor: colorScheme.onPrimaryContainer,
                ),
                child: Text('일정 생성', style: textTheme.labelLarge!.copyWith(color: colorScheme.onPrimary)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}