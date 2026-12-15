import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iron_log/core/app_colors.dart';
import 'package:iron_log/features/exercise_evolution/domain/exercise_evolution.dart';
import 'package:iron_log/features/exercise_evolution/presentation/providers/exercise_evolution_provider.dart';
import 'package:iron_log/features/exercise_evolution/presentation/providers/exercise_load_rule_provider.dart';
import 'package:iron_log/features/exercise_evolution/presentation/widgets/load_idea_notice_store.dart';

final loadIdeaNoticeVisibleProvider = FutureProvider<bool>((ref) async {
  return loadIdeaNoticeVisible();
});

class LoadIdeaMark extends ConsumerWidget {
  const LoadIdeaMark({
    super.key,
    required this.exerciseId,
    required this.sessionId,
    this.liveWork = const [],
  });

  final String exerciseId;
  final String? sessionId;
  final List<EvolutionPoint> liveWork;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (sessionId == null || sessionId!.isEmpty || exerciseId.isEmpty) {
      return const SizedBox.shrink();
    }
    final setsAsync = ref.watch(exerciseEvolutionSetsProvider);
    final rule = ref
        .watch(exerciseLoadRuleProvider((sessionId!, exerciseId)))
        .value
        ?.toCustomRule();
    final hint = setsAsync.maybeWhen(
      data: (sets) => loadIdeaForExercise(
        sets,
        sessionId!,
        exerciseId,
        liveWork: liveWork,
        customRule: rule,
      ),
      orElse: () => liveWork.isEmpty
          ? null
          : loadIdeaForExercise(
              const [],
              sessionId!,
              exerciseId,
              liveWork: liveWork,
              customRule: rule,
            ),
    );
    if (hint == null) return const SizedBox.shrink();
    final color = switch (hint.idea) {
      LoadIdea.raise => AppColors.success,
      LoadIdea.hold => const Color(0xFFB8860B),
      LoadIdea.ease => AppColors.error,
    };
    final icon = switch (hint.idea) {
      LoadIdea.raise => Icons.trending_up,
      LoadIdea.hold => Icons.trending_flat,
      LoadIdea.ease => Icons.trending_down,
    };
    return Semantics(
      button: true,
      label: '${hint.label}. Ideia de carga, não é prescrição.',
      child: IconButton(
        tooltip: hint.label,
        onPressed: () => _open(context, ref, hint),
        icon: Icon(icon, color: color),
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      ),
    );
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    LoadIdeaHint hint,
  ) async {
    final showNotice = await ref.read(loadIdeaNoticeVisibleProvider.future);
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(hint.label, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(hint.detail),
              if (showNotice) ...[
                const SizedBox(height: 16),
                Text(
                  'Isso é só um palpite do app. Não substitui um profissional. Suba a carga apenas se você estiver confortável.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () async {
                      await hideLoadIdeaNotice();
                      ref.invalidate(loadIdeaNoticeVisibleProvider);
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    child: const Text('Não mostrar este aviso de novo'),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class LoadIdeaNoticeBanner extends ConsumerWidget {
  const LoadIdeaNoticeBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visible = ref.watch(loadIdeaNoticeVisibleProvider);
    return visible.maybeWhen(
      data: (show) {
        if (!show) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Material(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Os ícones de subir, manter e segurar são um palpite. Não substituem um profissional. Faça isso só se estiver confortável.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () async {
                        await hideLoadIdeaNotice();
                        ref.invalidate(loadIdeaNoticeVisibleProvider);
                      },
                      child: const Text('Não mostrar de novo'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}
