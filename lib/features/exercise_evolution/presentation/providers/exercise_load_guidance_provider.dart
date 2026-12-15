import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iron_log/features/exercise_evolution/domain/load_guidance.dart';
import 'package:iron_log/features/exercise_evolution/presentation/providers/exercise_evolution_provider.dart';

/// Sugestão de carga por (sessionId, exerciseId). `null` sem histórico suficiente.
final exerciseLoadGuidanceProvider =
    FutureProvider.family<LoadGuidance?, (String, String)>((ref, key) async {
      final sets = await ref.watch(exerciseEvolutionSetsProvider.future);
      return loadGuidanceForExercise(sets, key.$1, key.$2);
    });
