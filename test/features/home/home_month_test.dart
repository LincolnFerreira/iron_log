import 'package:flutter_test/flutter_test.dart';
import 'package:iron_log/features/home/domain/home_month.dart';

void main() {
  test('meta padrão não é exibida', () {
    expect(showMonthlyGoal(null), isFalse);
    expect(showMonthlyGoal(12), isTrue);
  });

  test('sem resumo não vira número', () {
    expect(visibleHomeMonth(null, DateTime(2026, 12, 14)), isNull);
  });

  test('resumo de outro mês fica de fora', () {
    expect(
      visibleHomeMonth(
        const HomeMonthSummary(year: 2026, month: 11, workouts: 4, series: 40),
        DateTime(2026, 12, 14),
      ),
      isNull,
    );
  });

  test('resumo do mês corrente entra sem meta', () {
    final visible = visibleHomeMonth(
      const HomeMonthSummary(year: 2026, month: 12, workouts: 3, series: 30),
      DateTime(2026, 12, 14),
    );
    expect(visible?.workouts, 3);
    expect(visible?.series, 30);
  });
}
