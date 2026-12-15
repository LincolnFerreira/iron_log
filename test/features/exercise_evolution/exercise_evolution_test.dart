import 'package:flutter_test/flutter_test.dart';
import 'package:iron_log/features/exercise_evolution/domain/exercise_evolution.dart';
import 'package:iron_log/features/exercise_evolution/domain/load_guidance.dart';

EvolutionSet _set({
  String id = 'ex-1',
  String name = 'Remada T',
  required DateTime at,
  required double weight,
  required int reps,
  String? label,
  String unit = 'kg',
  String sessionId = '',
  String sessionName = '',
  String stationKey = '',
  String stationLabel = '',
}) {
  return EvolutionSet(
    exerciseId: id,
    exerciseName: name,
    performedAt: at,
    weight: weight,
    reps: reps,
    label: label,
    weightUnit: unit,
    sessionId: sessionId,
    sessionName: sessionName,
    stationKey: stationKey,
    stationLabel: stationLabel,
  );
}

void main() {
  test('ignora aquecimento e fica com a maior carga do dia', () {
    final series = evolutionTracks([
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
    ], looseSessionId, 'ex-1');

    expect(series, hasLength(1));
    expect(series.single.series.points, hasLength(1));
    expect(series.single.series.points.single.weight, 90);
    expect(series.single.series.points.single.reps, 5);
  });

  test('empate de carga fica com mais repetições', () {
    final series = evolutionTracks([
      _set(at: DateTime(2026, 6, 1, 19), weight: 80, reps: 4, label: 'Top Set'),
      _set(at: DateTime(2026, 6, 1, 19, 5), weight: 80, reps: 8, label: 'Top Set'),
    ], looseSessionId, 'ex-1');

    expect(series.single.series.points.single.reps, 8);
  });

  test('dois treinos no mesmo dia civil viram um ponto', () {
    final series = evolutionTracks([
      _set(at: DateTime(2026, 6, 2, 8), weight: 70, reps: 6),
      _set(at: DateTime(2026, 6, 2, 20), weight: 100, reps: 3),
    ], looseSessionId, 'ex-1');

    expect(series.single.series.points, hasLength(1));
    expect(series.single.series.points.single.weight, 100);
  });

  test('kg e lb da mesma sessão ficam em linhas separadas', () {
    final tracks = evolutionTracks([
      _set(
        at: DateTime(2026, 7, 1),
        weight: 20,
        reps: 8,
        unit: 'lbs',
        sessionId: 'push',
        stationKey: 'mach-a',
        stationLabel: 'Máquina A',
      ),
      _set(
        at: DateTime(2026, 7, 3),
        weight: 40,
        reps: 8,
        unit: 'kg',
        sessionId: 'push',
        stationKey: 'mach-a',
        stationLabel: 'Máquina A',
      ),
      _set(
        at: DateTime(2026, 7, 5),
        weight: 50,
        reps: 6,
        unit: 'kg',
        sessionId: 'push',
        stationKey: 'mach-b',
        stationLabel: 'Halter',
      ),
    ], 'push', 'ex-1');

    expect(tracks, hasLength(3));
    expect(tracks.map((track) => trackTitle(track)).toSet(), {
      'Máquina A · lbs',
      'Máquina A · kg',
      'Halter · kg',
    });
  });

  test('exercício de outra sessão não entra na lista', () {
    final options = evolutionExercises([
      _set(
        id: 'a',
        name: 'Supino',
        at: DateTime(2026, 1, 1),
        weight: 10,
        reps: 8,
        sessionId: 'push',
      ),
      _set(
        id: 'b',
        name: 'Agachamento',
        at: DateTime(2026, 1, 2),
        weight: 10,
        reps: 8,
        sessionId: 'legs',
      ),
    ], sessionId: 'push');

    expect(options.map((option) => option.name).toList(), ['Supino']);
  });

  test('variação fica negativa quando a carga cai', () {
    final series = evolutionTracks([
      _set(at: DateTime(2026, 8, 1), weight: 100, reps: 8),
      _set(at: DateTime(2026, 8, 8), weight: 80, reps: 6),
    ], looseSessionId, 'ex-1').single.series;

    expect(series.weightDelta, -20);
    expect(series.repsDelta, -2);
    expect(series.bestWeight, 100);
  });

  test('sessões ficam da mais recente para a mais antiga', () {
    final sessions = evolutionSessionSummaries([
      _set(
        id: 'a',
        name: 'Supino',
        at: DateTime(2026, 1, 1),
        weight: 10,
        reps: 8,
        sessionId: 'push',
        sessionName: 'Push',
      ),
      _set(
        id: 'b',
        name: 'Agachamento',
        at: DateTime(2026, 3, 1),
        weight: 10,
        reps: 8,
        sessionId: 'legs',
        sessionName: 'Pernas',
      ),
      _set(
        id: 'c',
        name: 'Rosca',
        at: DateTime(2026, 4, 1),
        weight: 10,
        reps: 8,
      ),
    ]);

    expect(sessions.map((session) => session.name).toList(), [
      'Pernas',
      'Push',
      'Fora de uma sessão',
    ]);
    expect(sessions.first.exerciseCount, 1);
  });

  test('três treinos na mesma carga ainda sugerem manter', () {
    final hint = loadIdea([
      EvolutionPoint(
        date: DateTime(2026, 11, 1),
        weight: 90,
        reps: 5,
        weightUnit: 'kg',
      ),
      EvolutionPoint(
        date: DateTime(2026, 11, 8),
        weight: 90,
        reps: 7,
        weightUnit: 'kg',
      ),
      EvolutionPoint(
        date: DateTime(2026, 11, 15),
        weight: 90,
        reps: 9,
        weightUnit: 'kg',
      ),
    ]);

    expect(hint?.idea, LoadIdea.hold);
  });

  test('série marcada hoje entra no palpite', () {
    final hint = loadIdea(
      pointsIncludingToday(
        [
          EvolutionPoint(
            date: DateTime(2026, 11, 1),
            weight: 90,
            reps: 5,
            weightUnit: 'kg',
          ),
        ],
        now: DateTime(2026, 11, 8, 19),
        unit: 'kg',
        today: [
          EvolutionPoint(
            date: DateTime(2026, 11, 8, 19),
            weight: 90,
            reps: 9,
            weightUnit: 'kg',
          ),
        ],
      ),
    );

    expect(hint?.idea, LoadIdea.hold);
  });

  test('queda de carga sugere manter, sem forçar subida', () {
    final hint = loadIdea([
      EvolutionPoint(
        date: DateTime(2026, 11, 1),
        weight: 90,
        reps: 8,
        weightUnit: 'kg',
      ),
      EvolutionPoint(
        date: DateTime(2026, 11, 8),
        weight: 80,
        reps: 6,
        weightUnit: 'kg',
      ),
    ]);

    expect(hint?.idea, LoadIdea.hold);
  });

  test('kg e lb não entram na mesma sugestão', () {
    final sets = [
      for (var day = 1; day <= 5; day++)
        _set(
          at: DateTime(2026, 1, day),
          weight: 100,
          reps: 8,
          unit: 'kg',
          sessionId: 's',
        ),
      for (var day = 1; day <= 5; day++)
        _set(
          at: DateTime(2026, 2, day),
          weight: 20,
          reps: 8,
          unit: 'lb',
          sessionId: 's',
        ),
    ];

    final guidance = loadGuidanceForExercise(sets, 's', 'ex-1');

    expect(guidance?.weightUnit, 'lb');
    expect(guidance?.sessionsConsidered, 5);
    expect(guidance?.kind, LoadGuidanceKind.raise);
    expect(guidance?.referenceLoad, 22.5);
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
