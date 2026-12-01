import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iron_log/features/training_place/presentation/widgets/station_picker_sheet.dart';
import 'package:iron_log/features/workout_day/domain/entities/workout_exercise.dart';
import 'package:iron_log/features/workout_day/presentation/workout_test_keys.dart';

/// Chip de contexto da estação associada ao exercício.
///
/// Contrato (012): renderizado SOMENTE quando `exercise.stationId != null` —
/// identifica a máquina pelo nickname e abre o seletor no toque para troca.
/// A limpeza da associação ficou no menu ⋮ do card ("Remover máquina"); o
/// long-press foi removido. O CTA "Escolher máquina" não existe mais aqui.
class StationContextChip extends ConsumerWidget {
  const StationContextChip({
    super.key,
    required this.exercise,
    required this.onStation,
  });

  final WorkoutExercise exercise;
  final void Function(String? stationId, String? stationNickname) onStation;

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
  ) async {
    await openStationPicker(
      context: context,
      ref: ref,
      exerciseId: exercise.movementId,
      onStation: onStation,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = exercise.stationNickname ?? 'Máquina';
    return GestureDetector(
      key: WorkoutTestKeys.stationChip,
      onTap: () => _open(context, ref),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
