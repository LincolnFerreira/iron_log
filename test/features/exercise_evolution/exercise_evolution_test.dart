import 'package:flutter_test/flutter_test.dart';
import 'package:iron_log/features/exercise_evolution/domain/exercise_evolution.dart';

EvolutionSet _set({
  String id = 'ex-1',
  String name = 'Remada T',
  required DateTime at,
  required double weight,
  required int reps,
  String? label,
  String unit = 'kg',
}) {
  return EvolutionSet(
    exerciseId: id,
    exerciseName: name,
    performedAt: at,
    weight: weight,
    reps: reps,
    label: label,
    weightUnit: unit,
  );
}

void main() {
  test('ignora aquecimento e fica com a maior carga do dia', () {
    final series = evolutionForExercise([
      _set(
        at: DateTime.utc(2026, 5, 4, 18),
        weight: 20,
        reps: 15,
        label: 'Warm-up',
      ),
      _set(
        at: DateTime.utc(2026, 5, 4, 18, 10),
        weight: 40,
        reps: 6,
        label: 'Feeder',
      ),
      _set(
        at: DateTime.utc(2026, 5, 4, 18, 20),
        weight: 90,
        reps: 5,
        label: 'Top Set',
      ),
      _set(
        at: DateTime.utc(2026, 5, 4, 18, 30),
        weight: 60,
        reps: 7,
        label: 'Back-Off',
      ),
    ], 'ex-1');

    expect(series, isNotNull);
    expect(series!.points, hasLength(1));
    expect(series.points.single.weight, 90);
    expect(series.points.single.reps, 5);
  });

  test('empate de carga fica com mais repetições', () {
    final series = evolutionForExercise([
      _set(at: DateTime(2026, 6, 1, 19), weight: 80, reps: 4, label: 'Top Set'),
      _set(at: DateTime(2026, 6, 1, 19, 5), weight: 80, reps: 8, label: 'Top Set'),
    ], 'ex-1');

    expect(series!.points.single.reps, 8);
  });

  test('dois treinos no mesmo dia civil viram um ponto', () {
    final series = evolutionForExercise([
      _set(at: DateTime(2026, 6, 2, 8), weight: 70, reps: 6),
      _set(at: DateTime(2026, 6, 2, 20), weight: 100, reps: 3),
    ], 'ex-1');

    expect(series!.points, hasLength(1));
    expect(series.points.single.weight, 100);
  });

  test('unidade com mais dias prevalece e a outra é contada', () {
    final series = evolutionForExercise([
      _set(at: DateTime(2026, 7, 1), weight: 20, reps: 8, unit: 'placa'),
      _set(at: DateTime(2026, 7, 3), weight: 40, reps: 8, unit: 'kg'),
      _set(at: DateTime(2026, 7, 5), weight: 50, reps: 6, unit: 'kg'),
    ], 'ex-1');

    expect(series!.weightUnit, 'kg');
    expect(series.points, hasLength(2));
    expect(series.ignoredDays, 1);
  });

  test('variação fica negativa quando a carga cai', () {
    final series = evolutionForExercise([
      _set(at: DateTime(2026, 8, 1), weight: 100, reps: 8),
      _set(at: DateTime(2026, 8, 8), weight: 80, reps: 6),
    ], 'ex-1')!;

    expect(series.weightDelta, -20);
    expect(series.repsDelta, -2);
    expect(series.bestWeight, 100);
  });

  test('lista de exercícios é única e alfabética', () {
    final options = evolutionExercises([
      _set(id: 'b', name: 'Voador', at: DateTime(2026, 1, 1), weight: 10, reps: 8),
      _set(id: 'a', name: 'Abdutora', at: DateTime(2026, 1, 2), weight: 10, reps: 8),
      _set(id: 'a', name: 'Abdutora', at: DateTime(2026, 1, 3), weight: 12, reps: 8),
    ]);

    expect(options.map((option) => option.name).toList(), ['Abdutora', 'Voador']);
  });
}
