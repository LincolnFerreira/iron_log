import 'package:flutter/material.dart';
import 'package:iron_log/core/app_colors.dart';
import 'package:iron_log/features/exercise_evolution/domain/exercise_load_rule.dart';
import 'package:iron_log/features/exercise_evolution/domain/load_guidance.dart';

/// Card da tela de gráfico: carga de referência, motivo e regra ativa
/// (feature 018, US1 e US2). Não é prescrição.
class LoadGuidanceCard extends StatelessWidget {
  const LoadGuidanceCard({
    super.key,
    required this.guidance,
    this.rule,
    this.onConfigure,
  });

  final LoadGuidance guidance;

  /// Regra salva, quando houver, para mostrar a meta no texto.
  final ExerciseLoadRule? rule;

  /// Abre a regra personalizada. Quando `null`, o botão não aparece.
  final VoidCallback? onConfigure;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unit = guidance.weightUnit;
    final count = guidance.sessionsConsidered;

    if (guidance.kind == LoadGuidanceKind.none) {
      return Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Ainda não há treinos suficientes para sugerir carga (mínimo 2).',
            style: theme.textTheme.bodyMedium,
          ),
        ),
      );
    }

    final raise = guidance.kind == LoadGuidanceKind.raise;
    final color = raise
        ? AppColors.success
        : theme.colorScheme.onSurfaceVariant;
    final ref = guidance.referenceLoad;
    final loadText = ref == null
        ? ''
        : '${_format(ref)} $unit';
    final saved = rule;
    final ruleText = guidance.ruleSource == LoadRuleSource.custom && saved != null
        ? 'Regra personalizada: ${saved.minReps} reps em ${saved.workoutsThreshold} treinos'
        : guidance.ruleSource == LoadRuleSource.custom
        ? 'Regra personalizada'
        : 'Regra automática';

    return Card(
      key: const Key('e2e_load_guidance_card'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              raise ? 'Subir carga' : 'Manter carga',
              style: theme.textTheme.titleSmall?.copyWith(color: color),
            ),
            const SizedBox(height: 6),
            Text(
              raise
                  ? 'Ideia para o próximo treino: $loadText.'
                  : 'Ideia para o próximo treino: repetir $loadText.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Considerando os últimos $count treinos.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 2),
            Text(ruleText, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Text(
              'Isso é só um palpite do app, não uma prescrição.',
              style: theme.textTheme.bodySmall,
            ),
            if (onConfigure != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onConfigure,
                  child: const Text('Configurar regra'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _format(double weight) => weight == weight.roundToDouble()
      ? weight.toStringAsFixed(0)
      : weight.toStringAsFixed(1);
}
