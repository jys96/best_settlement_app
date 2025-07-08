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

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _participantController = TextEditingController();
  // final TextEditingController _dateController = TextEditingController();
  // DateTime? _selectedDate;
  final List<String> _participants = [];
  final FocusNode _participantFocusNode = FocusNode(); // 참여자 입력 필드용

  @override
  void initState() {
    super.initState();
    scheduleViewModel = context.read<ScheduleViewModel>();
    scheduleViewModel.openBox(); // Hive 박스 오픈 및 초기 데이터 로드
  }

  @override
  void dispose() {  // FocusNode 해제
    _participantFocusNode.dispose();
    _titleController.dispose();
    _participantController.dispose();
    super.dispose();
  }

  /// 날짜 선택 다이얼로그
  // Future<void> _pickDate() async {
  //   final picked = await showDatePicker(
  //     context: context,
  //     initialDate: DateTime.now(),
  //     firstDate: DateTime(2000),
  //     lastDate: DateTime(2100),
  //   );
  //   if (picked != null) {
  //     setState(() {
  //       _selectedDate = picked;
  //       _dateController.text = "${picked.year}-${picked.month}-${picked.day}";
  //     });
  //   }
  // }

  /// 참여자 추가
  void _addParticipant() {
    final participant = _participantController.text.trim();
    if (participant.isNotEmpty) {
      setState(() {
        _participants.add(participant);
        _participantController.clear();
      });
    }
    // 참여자 추가 후 다시 포커스
    // Future.delayed(Duration(milliseconds: 50), () {
      _participantFocusNode.requestFocus();
    // });
  }

  /// 일정 생성 후 DetailPage로 이동
  void _createSchedule() async {
    if (_titleController.text.isEmpty || _participants.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('여행명과 참여자는 필수 입력 항목입니다.')),
      );
      return;
    }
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

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('새 일정 생성'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(labelText: '여행명 (필수)'),
            ),
            // TextField(
            //   controller: _dateController,
            //   decoration: InputDecoration(
            //     labelText: '날짜 (선택)',
            //     suffixIcon: IconButton(
            //       icon: Icon(Icons.calendar_today),
            //       onPressed: _pickDate,
            //     ),
            //   ),
            //   readOnly: true,
            // ),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(labelText: '참여자 추가'),
                    controller: _participantController,
                    focusNode: _participantFocusNode,
                    onSubmitted: (_) {
                      _addParticipant();
                    },
                    textInputAction: TextInputAction.done
                  ),
                ),
                SizedBox(width: 5),
                IconButton(
                  icon: Icon(Icons.add),
                  iconSize: 36,
                  onPressed: () {
                    _addParticipant();
                  },
                ),
              ],
            ),
            Wrap(
              spacing: 6.0,
              children: _participants.map((p) => InputChip(
                label: Text(p),
                onDeleted: () {
                  setState(() {
                    _participants.remove(p);
                  });
                }
              )).toList(),
            ),
            Spacer(),
            ElevatedButton(
              onPressed: _createSchedule,
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 60),
                backgroundColor: colorScheme.primaryContainer,
              ),
              child: Text('일정 생성', style: textTheme.labelLarge!.copyWith(color: colorScheme.onPrimary)),
            ),
          ],
        ),
      ),
    );
  }
}