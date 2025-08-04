class ScheduleValidator {
  static String? validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return '일정 제목을 입력해주세요.';
    }
    return null;
  }

  static String? validateParticipants(List<String>? participants) {
    if (participants == null || participants.isEmpty) {
      return '참여자를 1명 이상 추가해주세요.';
    }
    return null;
  }
}