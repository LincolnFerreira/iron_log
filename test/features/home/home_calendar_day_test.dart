import 'package:flutter_test/flutter_test.dart';
import 'package:iron_log/features/home/domain/home_calendar_day.dart';

void main() {
  test('um treino mostra o nome da sessão', () {
    final labels = homeDayLabels([
      HomeWorkoutMark(
        startedAt: DateTime(2026, 12, 1, 18),
        sessionName: 'Upper 1',
      ),
    ]);
    expect(labels[DateTime(2026, 12, 1)], ['Upper 1']);
  });

  test('dois treinos no mesmo dia mostram os dois nomes', () {
    final labels = homeDayLabels([
      HomeWorkoutMark(
        startedAt: DateTime(2026, 12, 1, 19),
        sessionName: 'Lower 1',
      ),
      HomeWorkoutMark(
        startedAt: DateTime(2026, 12, 1, 8),
        sessionName: 'Upper 1',
      ),
    ]);
    expect(labels[DateTime(2026, 12, 1)], ['Upper 1', 'Lower 1']);
  });

  test('treino sem sessão vira treino avulso', () {
    final labels = homeDayLabels([
      HomeWorkoutMark(startedAt: DateTime(2026, 12, 2, 10), loose: true),
    ]);
    expect(labels[DateTime(2026, 12, 2)], ['Treino avulso']);
  });

  test('dia sem treino não ganha nome', () {
    final labels = homeDayLabels([
      HomeWorkoutMark(
        startedAt: DateTime(2026, 12, 1, 10),
        sessionName: 'Upper 1',
      ),
    ]);
    expect(labels.containsKey(DateTime(2026, 12, 3)), isFalse);
  });
}
