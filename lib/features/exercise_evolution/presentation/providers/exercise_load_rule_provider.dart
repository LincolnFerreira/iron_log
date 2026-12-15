import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iron_log/core/providers/sync_providers.dart';
import 'package:iron_log/features/auth/auth.dart';
import 'package:iron_log/features/exercise_evolution/data/exercise_load_rule_repository.dart';
import 'package:iron_log/features/exercise_evolution/domain/exercise_load_rule.dart';

final exerciseLoadRuleRepositoryProvider =
    Provider<ExerciseLoadRuleRepository>((ref) {
      final userId = ref.watch(
        authStateProvider.select((s) => s.user?.uid ?? ''),
      );
      return ExerciseLoadRuleRepository(
        database: ref.read(driftDatabaseProvider),
        userId: userId,
      );
    });

/// Regra personalizada salva por (sessionId, exerciseId). `null` = automática.
final exerciseLoadRuleProvider =
    FutureProvider.family<ExerciseLoadRule?, (String, String)>((ref, key) {
      return ref
          .watch(exerciseLoadRuleRepositoryProvider)
          .find(sessionId: key.$1, exerciseId: key.$2);
    });
