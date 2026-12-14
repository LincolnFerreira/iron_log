class HomeWorkoutMark {
  const HomeWorkoutMark({
    required this.startedAt,
    this.sessionName,
    this.loose = false,
  });

  final DateTime startedAt;
  final String? sessionName;

  /// Treino concluído sem sessão do plano. Sem isso, nome vazio não vira rótulo.
  final bool loose;
}

/// Nomes por dia civil, na ordem de início. Dia sem treino não entra.
Map<DateTime, List<String>> homeDayLabels(List<HomeWorkoutMark> marks) {
  final grouped = <DateTime, List<HomeWorkoutMark>>{};
  for (final mark in marks) {
    final day = DateTime(
      mark.startedAt.year,
      mark.startedAt.month,
      mark.startedAt.day,
    );
    grouped.putIfAbsent(day, () => []).add(mark);
  }
  final labels = <DateTime, List<String>>{};
  for (final entry in grouped.entries) {
    final ordered = List<HomeWorkoutMark>.of(entry.value)
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    labels[entry.key] = [
      for (final mark in ordered)
        if (mark.sessionName != null && mark.sessionName!.trim().isNotEmpty)
          mark.sessionName!.trim()
        else if (mark.loose)
          'Treino avulso',
    ];
  }
  return labels;
}
