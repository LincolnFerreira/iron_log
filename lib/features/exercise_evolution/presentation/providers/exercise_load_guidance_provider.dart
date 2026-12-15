import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iron_log/features/exercise_evolution/domain/load_guidance.dart';
import 'package:iron_log/features/exercise_evolution/presentation/providers/exercise_evolution_provider.dart';
import 'package:iron_log/features/exercise_evolution/presentation/providers/exercise_load_rule_provider.dart';

/// Sugestão de carga por (sessionId, exerciseId). Usa a regra personalizada
/// do usuário quando existir; caso contrário, a automática.
final exerciseLoadGuidanceProvider =
    FutureProvider.family<LoadGuidance?, (String, String)>((ref, key) async {
      final sets = await ref.watch(exerciseEvolutionSetsProvider.future);
      final rule = await ref.watch(exerciseLoadRuleProvider(key).future);
      return loadGuidanceForExercise(
        sets,
        key.$1,
        key.$2,
        customRule: rule?.toCustomRule(),
      );
    });
