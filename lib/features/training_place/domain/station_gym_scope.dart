import 'package:iron_log/features/training_place/domain/repositories/training_place_repository.dart';

/// Escopo de estações candidatas para o treino atual.
///
/// - Uma única academia: escopo direto nela (estações sem academia também
///   entram, para não esconder máquinas ainda não anexadas).
/// - Várias academias: usa a academia do treino atual e exclui as sem escopo.
/// - Nenhuma academia: sem gymId, estações sem escopo entram.
Future<({String? gymId, bool includeUnscoped})> stationGymScope(
  TrainingPlaceRepository repo,
) async {
  final gyms = await repo.listGyms();
  if (gyms.length > 1) {
    return (gymId: await repo.gymIdForWorkout(), includeUnscoped: false);
  }
  return (
    gymId: gyms.isEmpty ? null : gyms.first.id,
    includeUnscoped: true,
  );
}
