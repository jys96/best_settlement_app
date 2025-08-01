import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../models/schedule.dart';

class ScheduleViewModel extends ChangeNotifier {
  static const String boxName = 'schedules';

  List<ScheduleModel> _schedules = [];
  List<ScheduleModel> get schedules => _schedules;

  final Box<ScheduleModel> _box = Hive.box<ScheduleModel>(boxName);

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

  // id를 이용하여 schedule 조회
  List<ScheduleModel> getScheduleById(String scheduleId) {
    return _box.values.where((e) => e.id == scheduleId).toList();
  }

  // id를 이용하여 schedule key 조회
  int getScheduleKeyById(String scheduleId) {
    return _box.keys.firstWhere((key) => _box.get(key)?.id == scheduleId);
  }

  // 데이터 추가
  Future<void> addSchedule(ScheduleModel schedule) async {
    await _box.add(schedule);
    loadSchedules();
  }

  // 데이터 수정
  Future<void> updateSchedule(schedule) async {
    final key = getScheduleKeyById(schedule.id);
    await _box.put(key, schedule);

    loadSchedules();
  }

  // 데이터 삭제
  Future<void> deleteScheduleById(String scheduleId) async {
    final key = getScheduleKeyById(scheduleId);
    await _box.delete(key);
    loadSchedules();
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
