class ExpenseValidator {
  static String? validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return '항목명을 입력해주세요.';
    }
    return null;
  }

  static String? validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return '금액을 입력해주세요.';
    }
    final amount = int.tryParse(value);
    if (amount == null) {
      return '숫자만 입력해주세요.';
    }
    if (amount <= 0) {
      return '0보다 큰 금액을 입력해주세요.';
    }
    return null;
  }

  static String? validatePayer(String? payer) {
    if (payer == null || payer.isEmpty) {
      return '결제자를 선택해주세요.';
    }
    return null;
  }

  static String? validatePayers(List<String>? payers) {
    if (payers == null || payers.isEmpty) {
      return '결제자를 1명 이상 선택해주세요.';
    }
    return null;
  }

  static String? validateParticipants(List<String>? participants) {
    if (participants == null || participants.isEmpty) {
      return '참여자를 1명 이상 선택해주세요.';
    }
    return null;
  }
}