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
    this.sessionId = '',
    this.sessionName = '',
    this.stationKey = '',
    this.stationLabel = '',
  });

  final String exerciseId;
  final String exerciseName;
  final DateTime performedAt;
  final double weight;
  final int reps;
  final String? label;
  final String weightUnit;

  /// Sessão do plano (Push, Pernas). Vazio quando o treino não nasceu de uma sessão.
  final String sessionId;
  final String sessionName;

  /// Equipamento usado naquele dia. Vazio quando o registro não trouxe estação.
  final String stationKey;
  final String stationLabel;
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

class SessionOption {
  const SessionOption({required this.id, required this.name});

  final String id;
  final String name;
}

class SessionSummary {
  const SessionSummary({
    required this.id,
    required this.name,
    required this.lastPerformed,
    required this.exerciseCount,
  });

  final String id;
  final String name;
  final DateTime lastPerformed;
  final int exerciseCount;
}

class ExerciseSummary {
  const ExerciseSummary({
    required this.id,
    required this.name,
    required this.lastDate,
    required this.lastWeight,
    required this.lastReps,
    required this.weightUnit,
    required this.weightDelta,
    required this.trackCount,
  });

  final String id;
  final String name;
  final DateTime lastDate;
  final double lastWeight;
  final int lastReps;
  final String weightUnit;
  final double weightDelta;
  final int trackCount;
}

/// Uma linha do gráfico: mesmo exercício, mesmo equipamento e mesma unidade.
class EvolutionTrack {
  const EvolutionTrack({
    required this.key,
    required this.stationLabel,
    required this.weightUnit,
    required this.series,
  });

  final String key;
  final String stationLabel;
  final String weightUnit;
  final ExerciseEvolutionSeries series;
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

const looseSessionId = 'sem-sessao';

List<SessionOption> evolutionSessions(List<EvolutionSet> sets) {
  final byId = <String, String>{};
  for (final set in sets) {
    if (!isWorkSet(set.label)) continue;
    final id = set.sessionId.isEmpty ? looseSessionId : set.sessionId;
    final name = set.sessionId.isEmpty
        ? 'Fora de uma sessão'
        : (set.sessionName.isEmpty ? 'Sessão' : set.sessionName);
    byId.putIfAbsent(id, () => name);
  }
  final options = byId.entries
      .map((entry) => SessionOption(id: entry.key, name: entry.value))
      .toList();
  options.sort((a, b) {
    if (a.id == looseSessionId) return 1;
    if (b.id == looseSessionId) return -1;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return options;
}

/// Sessões pelo treino mais recente. "Fora de uma sessão" fica no fim.
List<SessionSummary> evolutionSessionSummaries(List<EvolutionSet> sets) {
  final last = <String, DateTime>{};
  final names = <String, String>{};
  final exercises = <String, Set<String>>{};
  for (final set in sets) {
    if (!isWorkSet(set.label) || set.exerciseId.isEmpty) continue;
    final id = _sessionIdOf(set);
    final day = civilDay(set.performedAt);
    final current = last[id];
    if (current == null || day.isAfter(current)) last[id] = day;
    names[id] = id == looseSessionId
        ? 'Fora de uma sessão'
        : (set.sessionName.isEmpty ? 'Sessão' : set.sessionName);
    exercises.putIfAbsent(id, () => {}).add(set.exerciseId);
  }
  final summaries = [
    for (final entry in last.entries)
      SessionSummary(
        id: entry.key,
        name: names[entry.key] ?? 'Sessão',
        lastPerformed: entry.value,
        exerciseCount: exercises[entry.key]?.length ?? 0,
      ),
  ];
  summaries.sort((a, b) {
    if (a.id == looseSessionId) return 1;
    if (b.id == looseSessionId) return -1;
    return b.lastPerformed.compareTo(a.lastPerformed);
  });
  return summaries;
}

/// Exercícios da sessão, do mais recente ao mais antigo.
/// A carga mostrada é a da linha cujo último ponto é o mais novo.
List<ExerciseSummary> evolutionExerciseSummaries(
  List<EvolutionSet> sets,
  String sessionId,
) {
  final options = evolutionExercises(sets, sessionId: sessionId);
  final summaries = <ExerciseSummary>[];
  for (final option in options) {
    final tracks = evolutionTracks(sets, sessionId, option.id);
    if (tracks.isEmpty) continue;
    EvolutionTrack latest = tracks.first;
    for (final track in tracks) {
      if (track.series.last.date.isAfter(latest.series.last.date)) {
        latest = track;
      }
    }
    final last = latest.series.last;
    summaries.add(
      ExerciseSummary(
        id: option.id,
        name: option.name,
        lastDate: last.date,
        lastWeight: last.weight,
        lastReps: last.reps,
        weightUnit: latest.weightUnit,
        weightDelta: latest.series.weightDelta,
        trackCount: tracks.length,
      ),
    );
  }
  summaries.sort((a, b) => b.lastDate.compareTo(a.lastDate));
  return summaries;
}

List<ExerciseOption> evolutionExercises(
  List<EvolutionSet> sets, {
  String? sessionId,
}) {
  final byId = <String, String>{};
  for (final set in sets) {
    if (set.exerciseId.isEmpty || !isWorkSet(set.label)) continue;
    if (sessionId != null && _sessionIdOf(set) != sessionId) continue;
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

String _sessionIdOf(EvolutionSet set) =>
    set.sessionId.isEmpty ? looseSessionId : set.sessionId;

/// Um ponto por dia, separado por equipamento e por unidade.
/// kg e lb não entram na mesma linha. Duas máquinas da mesma sessão também não.
List<EvolutionTrack> evolutionTracks(
  List<EvolutionSet> sets,
  String sessionId,
  String exerciseId,
) {
  final mine = sets.where(
    (set) =>
        set.exerciseId == exerciseId &&
        _sessionIdOf(set) == sessionId &&
        isWorkSet(set.label),
  );
  final best = <String, EvolutionPoint>{};
  final labels = <String, String>{};
  String? name;
  for (final set in mine) {
    name ??= set.exerciseName;
    final unit = normalizeUnit(set.weightUnit);
    final station = set.stationKey;
    final trackKey = '$station|$unit';
    labels[trackKey] = set.stationLabel;
    final day = civilDay(set.performedAt);
    final pointKey = '$trackKey|${day.toIso8601String()}';
    final candidate = EvolutionPoint(
      date: day,
      weight: set.weight,
      reps: set.reps,
      weightUnit: unit,
    );
    final current = best[pointKey];
    if (current == null ||
        candidate.weight > current.weight ||
        (candidate.weight == current.weight && candidate.reps > current.reps)) {
      best[pointKey] = candidate;
    }
  }
  if (best.isEmpty || name == null) return const [];

  final grouped = <String, List<EvolutionPoint>>{};
  for (final entry in best.entries) {
    final trackKey = entry.key.split('|').take(2).join('|');
    grouped.putIfAbsent(trackKey, () => []).add(entry.value);
  }

  final tracks = <EvolutionTrack>[];
  for (final entry in grouped.entries) {
    final unit = entry.key.split('|').last;
    final points = [...entry.value]..sort((a, b) => a.date.compareTo(b.date));
    final stationLabel = (labels[entry.key] ?? '').trim();
    tracks.add(
      EvolutionTrack(
        key: entry.key,
        stationLabel: stationLabel,
        weightUnit: unit,
        series: ExerciseEvolutionSeries(
          exerciseId: exerciseId,
          exerciseName: name,
          weightUnit: unit,
          points: points,
          ignoredDays: 0,
        ),
      ),
    );
  }
  tracks.sort((a, b) {
    final count = b.series.points.length.compareTo(a.series.points.length);
    if (count != 0) return count;
    return a.key.compareTo(b.key);
  });
  return tracks;
}

enum LoadIdea { raise, hold, ease }

/// Palpite de carga a partir da linha mais recente. Não é prescrição.
class LoadIdeaHint {
  const LoadIdeaHint({
    required this.idea,
    required this.label,
    required this.detail,
  });

  final LoadIdea idea;
  final String label;
  final String detail;
}

LoadIdeaHint? loadIdeaForExercise(
  List<EvolutionSet> sets,
  String sessionId,
  String exerciseId, {
  List<EvolutionPoint> liveWork = const [],
  DateTime? now,
}) {
  final tracks = evolutionTracks(sets, sessionId, exerciseId);
  if (tracks.isEmpty && liveWork.isEmpty) return null;
  if (tracks.isEmpty) {
    return loadIdea(
      pointsIncludingToday(
        const [],
        now: now ?? DateTime.now(),
        unit: liveWork.first.weightUnit,
        today: liveWork,
      ),
    );
  }
  EvolutionTrack latest = tracks.first;
  for (final track in tracks) {
    if (track.series.last.date.isAfter(latest.series.last.date)) {
      latest = track;
    }
  }
  return loadIdea(
    pointsIncludingToday(
      latest.series.points,
      now: now ?? DateTime.now(),
      unit: latest.weightUnit,
      today: liveWork,
    ),
  );
}

/// Inclui o melhor trabalho já marcado hoje, para o palpite mudar durante o treino.
List<EvolutionPoint> pointsIncludingToday(
  List<EvolutionPoint> history, {
  required DateTime now,
  required String unit,
  required List<EvolutionPoint> today,
}) {
  if (today.isEmpty) return history;
  var best = today.first;
  for (final point in today.skip(1)) {
    if (point.weight > best.weight ||
        (point.weight == best.weight && point.reps > best.reps)) {
      best = point;
    }
  }
  final day = civilDay(now);
  final live = EvolutionPoint(
    date: day,
    weight: best.weight,
    reps: best.reps,
    weightUnit: normalizeUnit(unit),
  );
  final next = [...history];
  if (next.isNotEmpty && next.last.date == day) {
    final last = next.last;
    if (live.weight > last.weight ||
        (live.weight == last.weight && live.reps >= last.reps)) {
      next[next.length - 1] = live;
    }
    return next;
  }
  next.add(live);
  return next;
}

LoadIdeaHint? loadIdea(List<EvolutionPoint> points) {
  if (points.length < 2) return null;
  final last = points.last;
  final previous = points[points.length - 2];
  final window = points.length >= 3
      ? points.sublist(points.length - 3)
      : points;
  final flat = window.every((point) => _sameLoad(point.weight, last.weight));
  if (flat && last.reps - window.first.reps >= 3) {
    final step = last.weight >= 40
        ? 5.0
        : last.weight >= 20
        ? 2.5
        : 1.0;
    final next = last.weight + step;
    return LoadIdeaHint(
      idea: LoadIdea.raise,
      label: 'Subir',
      detail:
          'A carga ficou em ${_loadText(last.weight)} ${last.weightUnit} e as repetições foram de ${window.first.reps} para ${last.reps}. Ideia: testar perto de ${_loadText(next)} ${last.weightUnit} e ver se as repetições voltam perto de ${window.first.reps}.',
    );
  }
  if (last.weight + 0.51 < previous.weight ||
      (_sameLoad(last.weight, previous.weight) &&
          last.reps + 2 <= previous.reps)) {
    return LoadIdeaHint(
      idea: LoadIdea.ease,
      label: 'Segurar',
      detail:
          'A última vez ficou abaixo da anterior. Ideia: manter ou aliviar, sem forçar uma subida.',
    );
  }
  return LoadIdeaHint(
    idea: LoadIdea.hold,
    label: 'Manter',
    detail:
        'Ainda não aparece folga clara para subir. Ideia: repetir a última carga.',
  );
}

bool _sameLoad(double a, double b) => (a - b).abs() < 0.51;

String _loadText(double weight) {
  if (weight == weight.roundToDouble()) return weight.toStringAsFixed(0);
  return weight.toStringAsFixed(1);
}

String trackTitle(EvolutionTrack track) {
  final place = track.stationLabel.trim();
  if (place.isEmpty) return track.weightUnit;
  return '$place · ${track.weightUnit}';
}
