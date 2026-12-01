import 'package:flutter_test/flutter_test.dart';
import 'package:iron_log/features/training_place/domain/entities/gym.dart';
import 'package:iron_log/features/training_place/domain/repositories/training_place_repository.dart';
import 'package:iron_log/features/training_place/domain/station_gym_scope.dart';

import 'fake_training_place_repository.dart';

Gym _gym(String id) => Gym(
      id: id,
      name: 'Academia $id',
      updatedAt: DateTime(2026),
    );

void main() {
  TrainingPlaceRepository repoOf(FakeTrainingPlaceRepository fake) => fake;

  test('sem academias: gymId nulo e estações sem escopo incluídas', () async {
    final scope = await stationGymScope(
      repoOf(FakeTrainingPlaceRepository(gyms: const [])),
    );
    expect(scope.gymId, isNull);
    expect(scope.includeUnscoped, isTrue);
  });

  test(
      'uma academia: escopo direto na academia e estações sem escopo incluídas',
      () async {
    final scope = await stationGymScope(
      repoOf(FakeTrainingPlaceRepository(gyms: [_gym('g1')])),
    );
    expect(scope.gymId, 'g1');
    expect(scope.includeUnscoped, isTrue);
  });

  test('múltiplas academias: usa a academia do treino e exclui sem escopo',
      () async {
    final scope = await stationGymScope(
      repoOf(
        FakeTrainingPlaceRepository(
          gyms: [_gym('g1'), _gym('g2')],
          gymIdForWorkoutResult: 'g2',
        ),
      ),
    );
    expect(scope.gymId, 'g2');
    expect(scope.includeUnscoped, isFalse);
  });
}
