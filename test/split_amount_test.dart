import 'package:flutter_test/flutter_test.dart';

import 'package:best_settlement_app/service/split_amount.dart';

int _sum(Map<String, int> shares) => shares.values.fold(0, (a, b) => a + b);

void main() {
  test('나누어떨어지면 모두 같은 몫', () {
    expect(splitAmount(455000, ['a', 'b', 'c', 'd', 'e']),
        {'a': 91000, 'b': 91000, 'c': 91000, 'd': 91000, 'e': 91000});
  });

  test('나머지는 앞사람부터 1원씩 배정하고 합은 원금과 같다', () {
    final shares = splitAmount(20000, ['a', 'b', 'c']);
    expect(shares, {'a': 6667, 'b': 6667, 'c': 6666});
    expect(_sum(shares), 20000);
  });

  test('여러 금액·인원에서 몫의 합은 항상 원금과 같다', () {
    for (final amount in [1, 2, 999, 10000, 12345, 127220, 747870]) {
      for (var n = 1; n <= 7; n++) {
        final people = List.generate(n, (i) => 'p$i');
        expect(_sum(splitAmount(amount, people)), amount,
            reason: '$amount원 / $n명');
      }
    }
  });

  test('빈 목록이면 빈 결과', () {
    expect(splitAmount(10000, []), isEmpty);
  });
}
