import 'package:iron_log/features/exercise_evolution/domain/load_guidance.dart';

/// Limites da regra personalizada (spec 018, FR-007).
const exerciseLoadRuleMinRepsRange = (min: 1, max: 50);
const exerciseLoadRuleWorkoutsRange = (min: 1, max: 10);
const exerciseLoadRuleDefaultMinReps = 10;
const exerciseLoadRuleDefaultWorkouts = 4;

/// Regra personalizada salva pelo usuário para um exercício de uma sessão.
/// `sessionId` vazio quando o treino não veio de uma sessão do plano.
class ExerciseLoadRule {
  ExerciseLoadRule({
    required this.exerciseId,
    required this.sessionId,
    required this.minReps,
    required this.workoutsThreshold,
  }) {
    if (minReps < exerciseLoadRuleMinRepsRange.min ||
        minReps > exerciseLoadRuleMinRepsRange.max) {
      throw ArgumentError.value(minReps, 'minReps', 'deve estar entre 1 e 50');
    }
    if (workoutsThreshold < exerciseLoadRuleWorkoutsRange.min ||
        workoutsThreshold > exerciseLoadRuleWorkoutsRange.max) {
      throw ArgumentError.value(
        workoutsThreshold,
        'workoutsThreshold',
        'deve estar entre 1 e 10',
      );
    }
  }

  final String exerciseId;
  final String sessionId;
  final int minReps;
  final int workoutsThreshold;

  /// Converte para a forma usada pelo cálculo de `loadGuidance`.
  CustomLoadRule toCustomRule() => CustomLoadRule(
    minReps: minReps,
    workoutsThreshold: workoutsThreshold,
  );
}
