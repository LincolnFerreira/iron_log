class HomeSessionSlot {
  const HomeSessionSlot({required this.id, required this.order});

  final String id;
  final int order;
}

/// Sessão do card. O dia da semana não entra na conta.
String? resolveHomeSessionId({
  required List<HomeSessionSlot> sessions,
  String? draftSessionId,
  String? lastCompletedId,
  String? manualSessionId,
  DateTime? manualDay,
  required DateTime today,
}) {
  if (sessions.isEmpty) return null;
  final ordered = List<HomeSessionSlot>.of(sessions)
    ..sort((a, b) => a.order.compareTo(b.order));
  final ids = ordered.map((slot) => slot.id).toSet();

  if (draftSessionId != null && ids.contains(draftSessionId)) {
    return draftSessionId;
  }
  if (manualSessionId != null &&
      ids.contains(manualSessionId) &&
      manualDay != null &&
      _sameCivilDay(manualDay, today)) {
    return manualSessionId;
  }
  if (lastCompletedId != null && ids.contains(lastCompletedId)) {
    final index = ordered.indexWhere((slot) => slot.id == lastCompletedId);
    return ordered[(index + 1) % ordered.length].id;
  }
  return ordered.first.id;
}

bool _sameCivilDay(DateTime a, DateTime b) {
  final left = a.toLocal();
  final right = b.toLocal();
  return left.year == right.year &&
      left.month == right.month &&
      left.day == right.day;
}
