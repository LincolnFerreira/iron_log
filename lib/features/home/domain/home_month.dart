class HomeMonthSummary {
  const HomeMonthSummary({
    required this.year,
    required this.month,
    required this.workouts,
    required this.series,
  });

  final int year;
  final int month;
  final int workouts;
  final int series;
}

/// Resumo só entra na home se for do mês corrente. Sem resumo, não há número.
/// Meta só existe quando a pessoa definiu um alvo maior que zero.
bool showMonthlyGoal(int? goal) => goal != null && goal > 0;

HomeMonthSummary? visibleHomeMonth(HomeMonthSummary? saved, DateTime today) {
  if (saved == null) return null;
  final local = today.toLocal();
  if (saved.year != local.year || saved.month != local.month) return null;
  return saved;
}
