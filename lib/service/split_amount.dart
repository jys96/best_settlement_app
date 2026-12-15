/// 금액을 사람 수대로 나눈 몫을 돌려준다.
///
/// 나누어떨어지지 않는 나머지는 목록 앞쪽 사람부터 1원씩 더 배정해서
/// 몫의 합이 항상 원래 금액과 같도록 한다.
/// 예: 20,000원 / 3명 → 6,667 / 6,667 / 6,666
Map<String, int> splitAmount(int amount, List<String> people) {
  final shares = <String, int>{};
  if (people.isEmpty) return shares;

  final base = amount ~/ people.length;
  final remainder = amount % people.length;

  for (var i = 0; i < people.length; i++) {
    final share = base + (i < remainder ? 1 : 0);
    shares[people[i]] = (shares[people[i]] ?? 0) + share;
  }
  return shares;
}
