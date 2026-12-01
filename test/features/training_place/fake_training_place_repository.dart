import 'package:iron_log/features/training_place/domain/entities/exercise_station.dart';
import 'package:iron_log/features/training_place/domain/entities/gym.dart';
import 'package:iron_log/features/training_place/domain/repositories/training_place_repository.dart';

/// Falso repositório de training_place para testes de widget/unit: configura
/// academias e estações retornadas; grava chamadas relevantes (touchStation).
class FakeTrainingPlaceRepository implements TrainingPlaceRepository {
  FakeTrainingPlaceRepository({
    this.gyms = const [],
    this.gymIdForWorkoutResult,
    this.stations = const [],
  });

  final List<Gym> gyms;
  final String? gymIdForWorkoutResult;
  final List<ExerciseStation> stations;

  final List<String> touchedStationIds = [];

  @override
  Future<List<Gym>> listGyms() async => gyms;

  @override
  Future<String?> gymIdForWorkout() async => gymIdForWorkoutResult;

  @override
  Future<List<ExerciseStation>> listStations({
    required String exerciseId,
    String? gymId,
    bool includeUnscoped = false,
    int limit = 3,
  }) async =>
      stations.take(limit).toList();

  @override
  Future<void> touchStation(String id) async => touchedStationIds.add(id);

  @override
  Future<void> touchGym(String id) async {}

  @override
  Future<Gym> createGym(String name, {bool attachUnscopedStations = false}) =>
      throw UnimplementedError();

  @override
  Future<void> renameGym(String id, String name) => throw UnimplementedError();

  @override
  Future<ExerciseStation> createStation({
    required String exerciseId,
    required String nickname,
    String? gymId,
    String? brand,
  }) =>
      throw UnimplementedError();

  @override
  Future<ExerciseStation> renameStation(String id, String nickname) =>
      throw UnimplementedError();

  @override
  Future<void> archiveStation(String id) => throw UnimplementedError();
}
