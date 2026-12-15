import 'package:flutter/material.dart';
import 'package:iron_log/core/app_colors.dart';
import 'package:iron_log/features/exercise_evolution/domain/load_guidance.dart';

/// Chip "Subir carga" / "Manter carga" da lista de exercícios (feature 018, US1).
/// Não aparece quando não há sugestão (`LoadGuidanceKind.none`).
class LoadGuidanceChip extends StatelessWidget {
  const LoadGuidanceChip({super.key, required this.guidance});

  final LoadGuidance guidance;

  @override
  Widget build(BuildContext context) {
    if (guidance.kind == LoadGuidanceKind.none) {
      return const SizedBox.shrink();
    }
    final raise = guidance.kind == LoadGuidanceKind.raise;
    final color = raise
        ? AppColors.success
        : Theme.of(context).colorScheme.onSurfaceVariant;
    final chip = Semantics(
      label: raise ? 'Subir carga' : 'Manter carga',
      excludeSemantics: true,
      child: Container(
        key: const Key('e2e_load_guidance_chip'),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Text(
          raise ? 'Subir carga' : 'Manter carga',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color),
        ),
      ),
    );

    // Animação sutil só ao sugerir subida, uma vez, e desligada com
    // "reduzir movimento" do sistema (FR-011).
    if (!raise || MediaQuery.disableAnimationsOf(context)) return chip;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.scale(scale: 0.92 + 0.08 * value, child: child),
      ),
      child: chip,
    );
  }
}
