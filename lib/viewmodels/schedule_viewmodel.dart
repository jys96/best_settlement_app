import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../models/schedule.dart';

class ScheduleViewModel extends ChangeNotifier {
  static const String boxName = 'schedules';

  List<ScheduleModel> _schedules = [];
  List<ScheduleModel> get schedules => _schedules;

  final _box = Hive.box<ScheduleModel>(boxName);
  Box<ScheduleModel> get box => _box;
  late Box<ScheduleModel> _scheduleBox;

  // 데이터 로드
  void loadSchedules() {
    _schedules = _box.values.toList();
    notifyListeners();
  }

  // Hive 박스 오픈
  Future<void> openBox() async {
    await Hive.openBox<ScheduleModel>(boxName);
    loadSchedules();
  }

  // 데이터 추가
  Future<void> addSchedule(ScheduleModel schedule) async {
    await _box.add(schedule);
    loadSchedules();
  }

  // 데이터 수정
  Future<void> updateSchedule(int key, ScheduleModel schedule) async {
    await _box.put(key, schedule);
    loadSchedules();
  }

  // 데이터 삭제
  Future<void> deleteScheduleById(String scheduleId) async {
    final keyToDelete = _box.keys.firstWhere(
      (key) => _box.get(key)?.id == scheduleId,
      orElse: () => null,
    );

    if (keyToDelete != null) {
      await _box.delete(keyToDelete);
      loadSchedules();
    }
  }

  // 초기화 (모든 데이터 삭제)
  Future<void> clearSchedule() async {
    await _box.clear();
    loadSchedules();
  }

  // 전체 데이터 확인 (print 이용)
  @override
  String toString() {
    return 'ScheduleViewModel(schedules: $_schedules)';
  }
}
