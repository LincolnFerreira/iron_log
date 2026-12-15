import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iron_log/core/components/app_snackbar.dart';
import 'package:iron_log/features/exercise_evolution/domain/exercise_load_rule.dart';
import 'package:iron_log/features/exercise_evolution/presentation/providers/exercise_load_guidance_provider.dart';
import 'package:iron_log/features/exercise_evolution/presentation/providers/exercise_load_rule_provider.dart';

/// Abre a folha de regra personalizada de um exercício (feature 018, FR-007).
Future<void> showLoadRuleSheet(
  BuildContext context, {
  required String sessionId,
  required String exerciseId,
  ExerciseLoadRule? current,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _LoadRuleSheet(
      sessionId: sessionId,
      exerciseId: exerciseId,
      current: current,
    ),
  );
}

class _LoadRuleSheet extends ConsumerStatefulWidget {
  const _LoadRuleSheet({
    required this.sessionId,
    required this.exerciseId,
    this.current,
  });

  final String sessionId;
  final String exerciseId;
  final ExerciseLoadRule? current;

  @override
  ConsumerState<_LoadRuleSheet> createState() => _LoadRuleSheetState();
}

class _LoadRuleSheetState extends ConsumerState<_LoadRuleSheet> {
  late int _minReps;
  late int _workouts;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _minReps = widget.current?.minReps ?? exerciseLoadRuleDefaultMinReps;
    _workouts =
        widget.current?.workoutsThreshold ?? exerciseLoadRuleDefaultWorkouts;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final rule = ExerciseLoadRule(
        exerciseId: widget.exerciseId,
        sessionId: widget.sessionId,
        minReps: _minReps,
        workoutsThreshold: _workouts,
      );
      await ref.read(exerciseLoadRuleRepositoryProvider).save(rule);
      _refresh();
      if (!mounted) return;
      Navigator.of(context).pop();
      AppSnackbar.success(
        context: context,
        title: 'Regra salva',
        message: 'A sugestão agora usa a sua regra.',
      );
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnackbar.error(
        context: context,
        title: 'Não foi possível salvar',
        message: 'Tente de novo em instantes.',
      );
    }
  }

  Future<void> _useAutomatic() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Voltar à automática?'),
        content: const Text(
          'A sugestão deste exercício vai voltar a usar a regra padrão do app.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Voltar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(exerciseLoadRuleRepositoryProvider)
          .delete(sessionId: widget.sessionId, exerciseId: widget.exerciseId);
      _refresh();
      if (!mounted) return;
      Navigator.of(context).pop();
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnackbar.error(
        context: context,
        title: 'Não foi possível voltar',
        message: 'Tente de novo em instantes.',
      );
    }
  }

  void _refresh() {
    final key = (widget.sessionId, widget.exerciseId);
    ref.invalidate(exerciseLoadRuleProvider(key));
    ref.invalidate(exerciseLoadGuidanceProvider(key));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Sua regra de carga', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            'Suba a carga quando você bater a meta de repetições nos treinos seguidos abaixo, sem mudar a carga.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          _Stepper(
            label: 'Meta de repetições',
            value: _minReps,
            min: exerciseLoadRuleMinRepsRange.min,
            max: exerciseLoadRuleMinRepsRange.max,
            onChanged: (v) => setState(() => _minReps = v),
          ),
          const SizedBox(height: 8),
          _Stepper(
            label: 'Treinos seguidos',
            value: _workouts,
            min: exerciseLoadRuleWorkoutsRange.min,
            max: exerciseLoadRuleWorkoutsRange.max,
            onChanged: (v) => setState(() => _workouts = v),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: const Text('Salvar'),
          ),
          if (widget.current != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _saving ? null : _useAutomatic,
                child: const Text('Voltar à automática'),
              ),
            ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        IconButton(
          tooltip: 'Diminuir $label',
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 40,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          tooltip: 'Aumentar $label',
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
