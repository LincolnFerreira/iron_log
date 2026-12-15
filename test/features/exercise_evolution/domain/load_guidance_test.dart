import 'package:flutter_test/flutter_test.dart';
import 'package:iron_log/features/exercise_evolution/domain/exercise_evolution.dart';
import 'package:iron_log/features/exercise_evolution/domain/load_guidance.dart';

EvolutionPoint point(int day, double weight, int reps) => EvolutionPoint(
  date: DateTime(2026, 1, day),
  weight: weight,
  reps: reps,
  weightUnit: 'kg',
);

void main() {
  group('regra automática', () {
    test('sem pontos não sugere nada', () {
      final result = loadGuidance([]);
      expect(result.kind, LoadGuidanceKind.none);
      expect(result.referenceLoad, isNull);
    });

    test('um único ponto não sugere (FR-005)', () {
      final result = loadGuidance([point(1, 40, 10)]);
      expect(result.kind, LoadGuidanceKind.none);
      expect(result.sessionsConsidered, 1);
    });

    test('dois pontos com carga igual seguram a carga', () {
      final result = loadGuidance([point(1, 40, 10), point(2, 40, 10)]);
      expect(result.kind, LoadGuidanceKind.hold);
      expect(result.referenceLoad, 40);
      expect(result.sessionsConsidered, 2);
    });

    test('4 treinos sem subir carga sugerem subir (Q2)', () {
      final result = loadGuidance([
        point(1, 40, 10),
        point(2, 40, 10),
        point(3, 40, 10),
        point(4, 40, 10),
        point(5, 40, 10),
      ]);
      expect(result.kind, LoadGuidanceKind.raise);
      expect(result.referenceLoad, 45);
    });

    test('3 treinos sem subir ainda seguram', () {
      final result = loadGuidance([
        point(1, 40, 10),
        point(2, 40, 10),
        point(3, 40, 10),
        point(4, 40, 10),
      ]);
      expect(result.kind, LoadGuidanceKind.hold);
    });

    test('a contagem recomeça depois de uma subida de carga', () {
      final result = loadGuidance([
        point(1, 40, 10),
        point(2, 40, 10),
        point(3, 40, 10),
        point(4, 40, 10),
        point(5, 40, 10),
        point(6, 45, 10),
        point(7, 45, 10),
      ]);
      expect(result.kind, LoadGuidanceKind.hold);
      expect(result.referenceLoad, 45);
    });

    test('diferença dentro da tolerância de 0,5 kg não conta como subida', () {
      final result = loadGuidance([
        point(1, 40, 10),
        point(2, 40.4, 10),
        point(3, 40.4, 10),
        point(4, 40.4, 10),
        point(5, 40.4, 10),
      ]);
      expect(result.kind, LoadGuidanceKind.raise);
    });

    test('passo de carga segue a faixa de peso', () {
      final light = loadGuidance([
        point(1, 10, 10),
        point(2, 10, 10),
        point(3, 10, 10),
        point(4, 10, 10),
        point(5, 10, 10),
      ]);
      expect(light.referenceLoad, 11);

      final medium = loadGuidance([
        point(1, 25, 10),
        point(2, 25, 10),
        point(3, 25, 10),
        point(4, 25, 10),
        point(5, 25, 10),
      ]);
      expect(medium.referenceLoad, 27.5);
    });
  });

  group('regra personalizada', () {
    const rule = CustomLoadRule(minReps: 8, workoutsThreshold: 2);

    test('sugere subir quando as últimas N sessões atingem a meta', () {
      final result = loadGuidance([
        point(1, 40, 6),
        point(2, 40, 8),
        point(3, 40, 9),
      ], customRule: rule);
      expect(result.kind, LoadGuidanceKind.raise);
      expect(result.ruleSource, LoadRuleSource.custom);
      expect(result.sessionsConsidered, 2);
    });

    test('segura quando alguma das últimas N sessões fica abaixo da meta', () {
      final result = loadGuidance([
        point(1, 40, 10),
        point(2, 40, 7),
      ], customRule: rule);
      expect(result.kind, LoadGuidanceKind.hold);
    });

    test('segura quando a carga mudou dentro da janela', () {
      final result = loadGuidance([
        point(1, 40, 10),
        point(2, 42.5, 10),
      ], customRule: rule);
      expect(result.kind, LoadGuidanceKind.hold);
    });

    test('voltar à automática (sem regra) usa a regra automática', () {
      final result = loadGuidance([point(1, 40, 10), point(2, 40, 10)]);
      expect(result.ruleSource, LoadRuleSource.automatic);
    });
  });
}
