/// Uma série já realizada, no formato que o seletor de evolução entende.
class EvolutionSet {
  const EvolutionSet({
    required this.exerciseId,
    required this.exerciseName,
    required this.performedAt,
    required this.weight,
    required this.reps,
    required this.label,
    required this.weightUnit,
  });

  final String exerciseId;
  final String exerciseName;
  final DateTime performedAt;
  final double weight;
  final int reps;
  final String? label;
  final String weightUnit;
}

class EvolutionPoint {
  const EvolutionPoint({
    required this.date,
    required this.weight,
    required this.reps,
    required this.weightUnit,
  });

  final DateTime date;
  final double weight;
  final int reps;
  final String weightUnit;
}

class ExerciseOption {
  const ExerciseOption({required this.id, required this.name});

  final String id;
  final String name;
}

class ExerciseEvolutionSeries {
  const ExerciseEvolutionSeries({
    required this.exerciseId,
    required this.exerciseName,
    required this.weightUnit,
    required this.points,
    required this.ignoredDays,
  });

  final String exerciseId;
  final String exerciseName;
  final String weightUnit;
  final List<EvolutionPoint> points;
  final int ignoredDays;

  double get bestWeight {
    var best = points.first.weight;
    for (final point in points) {
      if (point.weight > best) best = point.weight;
    }
    return best;
  }

  double get weightDelta => points.last.weight - points.first.weight;

  int get repsDelta => points.last.reps - points.first.reps;

  EvolutionPoint get last => points.last;
}

const _unitRank = ['kg', 'lbs', 'placa'];

bool isWorkSet(String? label) {
  final normalized = (label ?? '').trim().toLowerCase();
  return normalized != 'warm-up' && normalized != 'feeder';
}

String normalizeUnit(String? unit) {
  final value = (unit ?? '').trim().toLowerCase();
  if (value.isEmpty) return 'kg';
  return value;
}

DateTime civilDay(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}

List<ExerciseOption> evolutionExercises(List<EvolutionSet> sets) {
  final byId = <String, String>{};
  for (final set in sets) {
    if (set.exerciseId.isEmpty) continue;
    byId.putIfAbsent(set.exerciseId, () => set.exerciseName);
  }
  final options = byId.entries
      .map((entry) => ExerciseOption(id: entry.key, name: entry.value))
      .toList();
  options.sort(
    (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
  );
  return options;
}

/// Um ponto por dia civil, só com série de trabalho, numa única unidade.
ExerciseEvolutionSeries? evolutionForExercise(
  List<EvolutionSet> sets,
  String exerciseId,
) {
  final mine = sets.where((set) => set.exerciseId == exerciseId).toList();
  if (mine.isEmpty) return null;
  final name = mine.first.exerciseName;

  final bestByDayAndUnit = <String, EvolutionPoint>{};
  for (final set in mine) {
    if (!isWorkSet(set.label)) continue;
    final day = civilDay(set.performedAt);
    final unit = normalizeUnit(set.weightUnit);
    final key = '${day.toIso8601String()}|$unit';
    final candidate = EvolutionPoint(
      date: day,
      weight: set.weight,
      reps: set.reps,
      weightUnit: unit,
    );
    final current = bestByDayAndUnit[key];
    if (current == null ||
        candidate.weight > current.weight ||
        (candidate.weight == current.weight && candidate.reps > current.reps)) {
      bestByDayAndUnit[key] = candidate;
    }
  }
  if (bestByDayAndUnit.isEmpty) return null;

  final byUnit = <String, List<EvolutionPoint>>{};
  for (final point in bestByDayAndUnit.values) {
    byUnit.putIfAbsent(point.weightUnit, () => []).add(point);
  }
  final units = byUnit.keys.toList()
    ..sort((a, b) {
      final count = byUnit[b]!.length.compareTo(byUnit[a]!.length);
      if (count != 0) return count;
      return _unitRank.indexOf(a).compareTo(_unitRank.indexOf(b));
    });
  final chosen = units.first;
  final points = [...byUnit[chosen]!]..sort((a, b) => a.date.compareTo(b.date));
  final ignored = byUnit.entries
      .where((entry) => entry.key != chosen)
      .fold<int>(0, (sum, entry) => sum + entry.value.length);

  return ExerciseEvolutionSeries(
    exerciseId: exerciseId,
    exerciseName: name,
    weightUnit: chosen,
    points: points,
    ignoredDays: ignored,
  );
}
