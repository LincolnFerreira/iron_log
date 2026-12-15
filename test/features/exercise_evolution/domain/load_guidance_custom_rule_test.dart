import 'package:flutter_test/flutter_test.dart';
import 'package:iron_log/features/exercise_evolution/domain/exercise_evolution.dart';
import 'package:iron_log/features/exercise_evolution/domain/exercise_load_rule.dart';
import 'package:iron_log/features/exercise_evolution/domain/load_guidance.dart';

EvolutionPoint _p(int day, double weight, int reps) => EvolutionPoint(
  date: DateTime(2026, 1, day),
  weight: weight,
  reps: reps,
  weightUnit: 'kg',
);

void main() {
  final rule = ExerciseLoadRule(
    exerciseId: 'ex',
    sessionId: 's',
    minReps: 10,
    workoutsThreshold: 3,
  );

  group('regra personalizada', () {
    test('sugere subir quando a meta é batida em todos os treinos da janela', () {
      final points = [_p(1, 40, 6), _p(2, 40, 10), _p(3, 40, 11), _p(4, 40, 12)];
      final g = loadGuidance(points, customRule: rule.toCustomRule());
      expect(g.kind, LoadGuidanceKind.raise);
      expect(g.ruleSource, LoadRuleSource.custom);
      expect(g.sessionsConsidered, 3);
      expect(g.referenceLoad, 45.0);
    });

    test('mantém quando um treino da janela não bate a meta', () {
      final points = [_p(1, 40, 12), _p(2, 40, 8), _p(3, 40, 11), _p(4, 40, 12)];
      final g = loadGuidance(points, customRule: rule.toCustomRule());
      expect(g.kind, LoadGuidanceKind.hold);
      expect(g.referenceLoad, 40.0);
    });

    test('mantém quando ainda não há treinos suficientes para a janela', () {
      final points = [_p(1, 40, 12), _p(2, 40, 12)];
      final g = loadGuidance(points, customRule: rule.toCustomRule());
      expect(g.kind, LoadGuidanceKind.hold);
      expect(g.ruleSource, LoadRuleSource.custom);
    });

    test('voltar à automática usa a regra padrão de 4 treinos', () {
      // 5 treinos sem subida: a automática sugere subir (limite de 4).
      final points = [
        _p(1, 40, 12),
        _p(2, 40, 12),
        _p(3, 40, 12),
        _p(4, 40, 12),
        _p(5, 40, 12),
      ];
      final custom = loadGuidance(points, customRule: rule.toCustomRule());
      final automatic = loadGuidance(points);
      expect(custom.ruleSource, LoadRuleSource.custom);
      expect(automatic.ruleSource, LoadRuleSource.automatic);
      expect(automatic.kind, LoadGuidanceKind.raise);
    });
  });

  group('ExerciseLoadRule validação', () {
    test('aceita os limites', () {
      expect(
        () => ExerciseLoadRule(
          exerciseId: 'e',
          sessionId: 's',
          minReps: 50,
          workoutsThreshold: 1,
        ),
        returnsNormally,
      );
    });

    test('recusa meta de reps fora de 1..50', () {
      expect(
        () => ExerciseLoadRule(
          exerciseId: 'e',
          sessionId: 's',
          minReps: 0,
          workoutsThreshold: 4,
        ),
        throwsArgumentError,
      );
      expect(
        () => ExerciseLoadRule(
          exerciseId: 'e',
          sessionId: 's',
          minReps: 51,
          workoutsThreshold: 4,
        ),
        throwsArgumentError,
      );
    });

    test('recusa treinos fora de 1..10', () {
      expect(
        () => ExerciseLoadRule(
          exerciseId: 'e',
          sessionId: 's',
          minReps: 10,
          workoutsThreshold: 11,
        ),
        throwsArgumentError,
      );
    });
  });
}
