import 'package:iron_log/features/exercise_evolution/domain/exercise_evolution.dart';

enum LoadGuidanceKind { raise, hold, none }

enum LoadRuleSource { automatic, custom }

class LoadGuidance {
  const LoadGuidance({
    required this.kind,
    required this.ruleSource,
    required this.sessionsConsidered,
    required this.referenceLoad,
    required this.weightUnit,
  });

  final LoadGuidanceKind kind;
  final LoadRuleSource ruleSource;
  final int sessionsConsidered;

  /// Carga de referência para o próximo treino. `null` quando não há sugestão.
  final double? referenceLoad;
  final String weightUnit;
}

/// Mínimo de pontos (sessões) para exibir qualquer sugestão (FR-005).
const loadGuidanceMinSessions = 2;

/// Treinos sem subida de carga até a regra automática sugerir subir (Q2).
const automaticWorkoutsBeforeRaise = 4;

/// Tolerância para considerar a carga igual (mesma de `loadIdea`).
const loadGuidanceTolerance = 0.51;

/// Regra personalizada do usuário (FR-007). Quando `null`, vale a automática.
class CustomLoadRule {
  const CustomLoadRule({required this.minReps, required this.workoutsThreshold});

  final int minReps;
  final int workoutsThreshold;
}

/// Calcula a sugestão a partir dos pontos por dia de uma linha de evolução.
///
/// Os pontos devem estar em ordem cronológica crescente (como `evolutionTracks`
/// entrega). Não é prescrição: é um indicador para o próximo treino.
LoadGuidance loadGuidance(
  List<EvolutionPoint> points, {
  CustomLoadRule? customRule,
}) {
  final unit = points.isEmpty ? 'kg' : points.last.weightUnit;

  if (points.length < loadGuidanceMinSessions) {
    return LoadGuidance(
      kind: LoadGuidanceKind.none,
      ruleSource: customRule == null
          ? LoadRuleSource.automatic
          : LoadRuleSource.custom,
      sessionsConsidered: points.length,
      referenceLoad: null,
      weightUnit: unit,
    );
  }

  final last = points.last;
  if (customRule != null) {
    return _customGuidance(points, customRule, unit);
  }

  final sinceRaise = _pointsSinceLastRaise(points);
  final raise = sinceRaise >= automaticWorkoutsBeforeRaise;
  return LoadGuidance(
    kind: raise ? LoadGuidanceKind.raise : LoadGuidanceKind.hold,
    ruleSource: LoadRuleSource.automatic,
    sessionsConsidered: points.length,
    referenceLoad: raise ? last.weight + _stepFor(last.weight) : last.weight,
    weightUnit: unit,
  );
}

LoadGuidance _customGuidance(
  List<EvolutionPoint> points,
  CustomLoadRule rule,
  String unit,
) {
  final last = points.last;
  final window = points.length >= rule.workoutsThreshold
      ? points.sublist(points.length - rule.workoutsThreshold)
      : points;
  final enoughWorkouts = window.length >= rule.workoutsThreshold;
  final sameLoad = window.every((p) => _sameLoad(p.weight, last.weight));
  final metReps = window.every((p) => p.reps >= rule.minReps);
  final raise = enoughWorkouts && sameLoad && metReps;

  return LoadGuidance(
    kind: raise ? LoadGuidanceKind.raise : LoadGuidanceKind.hold,
    ruleSource: LoadRuleSource.custom,
    sessionsConsidered: window.length,
    referenceLoad: raise ? last.weight + _stepFor(last.weight) : last.weight,
    weightUnit: unit,
  );
}

/// Quantos pontos existem depois da última subida de carga (> tolerância).
int _pointsSinceLastRaise(List<EvolutionPoint> points) {
  for (var i = points.length - 1; i >= 1; i--) {
    if (points[i].weight > points[i - 1].weight + loadGuidanceTolerance) {
      return points.length - 1 - i;
    }
  }
  return points.length - 1;
}

double _stepFor(double weight) {
  if (weight >= 40) return 5.0;
  if (weight >= 20) return 2.5;
  return 1.0;
}

bool _sameLoad(double a, double b) => (a - b).abs() < loadGuidanceTolerance;

/// Sugestão para um exercício de uma sessão, usando a forma de trabalho mais
/// recente (mesma escolha de `loadIdeaForExercise`). `null` sem histórico.
LoadGuidance? loadGuidanceForExercise(
  List<EvolutionSet> sets,
  String sessionId,
  String exerciseId, {
  CustomLoadRule? customRule,
}) {
  final tracks = evolutionTracks(sets, sessionId, exerciseId);
  if (tracks.isEmpty) return null;
  var latest = tracks.first;
  for (final track in tracks) {
    if (track.series.last.date.isAfter(latest.series.last.date)) {
      latest = track;
    }
  }
  return loadGuidance(latest.series.points, customRule: customRule);
}
