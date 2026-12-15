import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iron_log/core/app_colors.dart';
import 'package:iron_log/core/extensions/string_extensions.dart';
import 'package:iron_log/features/exercise_evolution/domain/exercise_evolution.dart';
import 'package:iron_log/features/exercise_evolution/presentation/widgets/load_idea_mark.dart';
import 'package:iron_log/features/training_place/domain/entities/exercise_query_key.dart';
import 'package:iron_log/features/training_place/domain/station_equipment_gate.dart';
import 'package:iron_log/features/training_place/domain/station_gym_scope.dart';
import 'package:iron_log/features/training_place/presentation/widgets/station_context_chip.dart';
import 'package:iron_log/features/training_place/presentation/widgets/station_picker_sheet.dart';
import 'package:iron_log/features/training_place/training_place_providers.dart';
import 'package:iron_log/features/workout_day/domain/entities/series_entry.dart';
import 'package:iron_log/features/workout_day/domain/entities/suggestion_result.dart';
import 'package:iron_log/features/workout_day/domain/entities/technique_block.dart';
import 'package:iron_log/features/workout_day/domain/entities/weight_unit.dart';
import 'package:iron_log/features/workout_day/domain/entities/workout_exercise.dart';
import 'package:iron_log/features/workout_day/domain/enums/workout_screen_mode.dart';
import 'package:iron_log/features/workout_day/domain/mappers/technique_block_mapper.dart';
import 'package:iron_log/features/workout_day/presentation/components/atoms/ai_suggestion_chip.dart';
import 'package:iron_log/features/workout_day/presentation/components/atoms/custom_badge.dart';
import 'package:iron_log/features/workout_day/presentation/components/atoms/dashed_action_button.dart';
import 'package:iron_log/features/workout_day/presentation/components/atoms/exercise_history_chip.dart';
import 'package:iron_log/features/workout_day/presentation/components/molecules/exercise_history_modal.dart';
import 'package:iron_log/features/workout_day/presentation/components/molecules/quick_fill_chips.dart';
import 'package:iron_log/features/workout_day/presentation/exercise_card_styles.dart';
import 'package:iron_log/features/workout_day/presentation/exercise_tag_styles.dart';
import 'package:iron_log/features/workout_day/presentation/providers/exercise_last_sets_provider.dart';
import 'package:iron_log/features/workout_day/presentation/providers/exercise_suggestion_provider.dart';
import 'package:iron_log/features/workout_day/presentation/providers/workout_day_provider.dart';
import 'package:iron_log/features/workout_day/presentation/providers/workout_ui_feedback_provider.dart';
import 'package:iron_log/features/workout_day/presentation/widgets/technique/technique_block_list.dart';
import 'package:iron_log/features/workout_day/presentation/workout_test_keys.dart';

class ExerciseCard extends ConsumerStatefulWidget {
  final WorkoutExercise exercise;
  final Function(WorkoutExercise)? onExerciseUpdated;
  final String? sessionId; // ID da sessão para remoção
  final int? index; // Índice para o drag and drop

  const ExerciseCard({
    super.key,
    required this.exercise,
    this.onExerciseUpdated,
    this.sessionId,
    this.index,
  });

  @override
  ConsumerState<ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends ConsumerState<ExerciseCard> {
  late int _series;
  late String _reps;
  late String _weight;
  late int _rir;
  late int _restTime;
  late WeightUnit _weightUnit;
  late String _notes;

  /// Authoritative technique blocks. ExerciseCard is the single owner.
  List<TechniqueBlock> _blocks = const [];

  bool _isSuggestionLoading = false;
  bool _isSuggestionExpanded = false;
  SuggestionResult? _suggestion;

  /// 012: pré-seleção de estação única executada no máximo uma vez por
  /// exercício deste card (comportamento migrado do StationContextChip).
  bool _stationPreselected = false;

  @override
  void initState() {
    super.initState();
    _series = widget.exercise.series;
    _reps = widget.exercise.reps;
    _weight = widget.exercise.weight;
    _rir = widget.exercise.rir;
    _restTime = widget.exercise.restTime;
    _weightUnit = widget.exercise.weightUnit;
    _notes = widget.exercise.notes ?? '';
    _blocks = _buildBlocks(widget.exercise);
    _series = TechniqueBlockMapper.flattenBlocks(_blocks).length;
    _scheduleStationPreselect();
  }

  /// 012 (FR-08): pré-seleção automática quando há exatamente uma estação
  /// candidata — sem exibir chip "vazio" e sem interação do usuário.
  void _scheduleStationPreselect() {
    if (_stationPreselected || widget.exercise.stationId != null) return;
    if (ref.read(workoutScreenModeProvider) == WorkoutScreenMode.template) {
      return;
    }
    if (!stationEquipmentRequiresStation(widget.exercise.equipmentName)) {
      return;
    }
    _stationPreselected = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _preselectStation());
  }

  Future<void> _preselectStation() async {
    if (!mounted || widget.exercise.stationId != null) return;
    final repo = ref.read(trainingPlaceRepositoryProvider);
    final scope = await stationGymScope(repo);
    final stations = await repo.listStations(
      exerciseId: widget.exercise.movementId,
      gymId: scope.gymId,
      includeUnscoped: scope.includeUnscoped,
      limit: 1,
    );
    if (!mounted || stations.isEmpty || widget.exercise.stationId != null) {
      return;
    }
    final station = stations.first;
    _applyStation(station.id, station.nickname);
  }

  List<TechniqueBlock> _buildBlocks(WorkoutExercise exercise) {
    return TechniqueBlockMapper.ensureBlocks(exercise);
  }

  void _syncSeriesCount() {
    _series = TechniqueBlockMapper.flattenBlocks(_blocks).length;
  }

  List<SeriesEntry> get _currentEntries =>
      TechniqueBlockMapper.flattenBlocks(_blocks);

  List<EvolutionPoint> _liveWorkPoints() {
    final points = <EvolutionPoint>[];
    for (final entry in _currentEntries) {
      if (!entry.done || entry.type == 0 || entry.type == 1) continue;
      final weight = double.tryParse(entry.weight.replaceAll(',', '.'));
      final reps = int.tryParse(entry.reps);
      if (weight == null || reps == null) continue;
      points.add(
        EvolutionPoint(
          date: DateTime.now(),
          weight: weight,
          reps: reps,
          weightUnit: _weightUnit.label,
        ),
      );
    }
    return points;
  }

  void _setBlocks(List<TechniqueBlock> blocks) {
    _blocks = blocks;
    _syncSeriesCount();
  }

  @override
  void didUpdateWidget(covariant ExerciseCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Robust sync: compare important fields and entries content rather than
    // relying on `==` which is identity-by-id for WorkoutExercise.
    bool blocksDiffer(List<TechniqueBlock> a, List<TechniqueBlock> b) {
      final flatA = TechniqueBlockMapper.flattenBlocks(a);
      final flatB = TechniqueBlockMapper.flattenBlocks(b);
      if (flatA.length != flatB.length) return true;
      for (var i = 0; i < flatA.length; i++) {
        final x = flatA[i];
        final y = flatB[i];
        if (x.weight != y.weight ||
            x.reps != y.reps ||
            x.done != y.done ||
            x.type != y.type ||
            x.isDerived != y.isDerived) {
          return true;
        }
      }
      return false;
    }

    final oldEx = oldWidget.exercise;
    final newEx = widget.exercise;

    final bool significantChange =
        !identical(newEx, oldEx) ||
        newEx.series != oldEx.series ||
        newEx.reps != oldEx.reps ||
        newEx.weight != oldEx.weight ||
        newEx.rir != oldEx.rir ||
        newEx.restTime != oldEx.restTime ||
        newEx.weightUnit != oldEx.weightUnit ||
        newEx.notes != oldEx.notes ||
        blocksDiffer(newEx.blocks.isNotEmpty ? newEx.blocks : TechniqueBlockMapper.ensureBlocks(newEx), _blocks);

    if (significantChange) {
      setState(() {
        _series = newEx.series;
        _reps = newEx.reps;
        _weight = newEx.weight;
        _rir = newEx.rir;
        _restTime = newEx.restTime;
        _weightUnit = newEx.weightUnit;
        _notes = newEx.notes ?? '';
        final incomingBlocks = TechniqueBlockMapper.ensureBlocks(newEx);
        final incomingLen =
            TechniqueBlockMapper.flattenBlocks(incomingBlocks).length;
        final localLen = _currentEntries.length;

        if (incomingLen >= localLen) {
          // Provider tem o mesmo número ou mais séries — aceita.
          _blocks = incomingBlocks;
          _syncSeriesCount();
        } else if (incomingLen > 0) {
          // Nunca encolher séries locais (ex.: footer com estado stale).
          // Só aplica peso/reps/done nas séries sobrepostas.
          var merged = List.of(_blocks);
          final incomingFlat =
              TechniqueBlockMapper.flattenBlocks(incomingBlocks);
          for (var i = 0; i < incomingFlat.length; i++) {
            final next = TechniqueBlockMapper.mapFlatEntry(
              merged,
              i,
              (e) => e.copyWith(
                weight: incomingFlat[i].weight,
                reps: incomingFlat[i].reps,
                done: incomingFlat[i].done,
              ),
            );
            if (next != null) merged = next;
          }
          _blocks = merged;
          _syncSeriesCount();
        }
      });
    }

    // 012: exercício trocado dentro do card (movementId mudou) — permite
    // nova pré-seleção para o novo movimento, se aplicável.
    if (oldEx.movementId != newEx.movementId) {
      _stationPreselected = false;
      _scheduleStationPreselect();
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: WorkoutTestKeys.exerciseCard(widget.exercise.id),
      child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with name and tag
          Row(
            children: [
              // Drag handle - apenas ativo quando index é fornecido
              if (widget.index != null)
                ReorderableDragStartListener(
                  index: widget.index!,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.drag_indicator,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      size: 20,
                    ),
                  ),
                ),
              if (widget.index != null) const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    ref
                        .read(workoutFooterFocusProvider.notifier)
                        .state = WorkoutFooterFocus(
                      exerciseId: widget.exercise.id,
                      seriesIndex: 0,
                    );
                  },
                  child: Text(
                    widget.exercise.name.toTitleCase(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              LoadIdeaMark(
                exerciseId: widget.exercise.id,
                sessionId: widget.sessionId,
                liveWork: _liveWorkPoints(),
              ),
              CustomBadge(
                text: widget.exercise.tag.label,
                backgroundColor: exerciseTagColor(widget.exercise.tag).withValues(
                  alpha: 0.12,
                ),
                textColor: exerciseTagColor(widget.exercise.tag),
              ),
              // Menu button
              PopupMenuButton<String>(
                onSelected: (value) => _handleMenuAction(value),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(
                          Icons.edit,
                          size: 18,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        SizedBox(width: 8),
                        Text('Editar'),
                      ],
                    ),
                  ),
                  // 012: entrada de máquina pelo menu — sem CTA na fileira
                  // de chips quando não há estação selecionada.
                  if (_stationGateActive(ref)) ...[
                    PopupMenuItem(
                      value: 'choose_station',
                      key: WorkoutTestKeys.chooseStationMenu,
                      child: Row(
                        children: [
                          Icon(
                            Icons.precision_manufacturing,
                            size: 18,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            widget.exercise.stationId == null
                                ? 'Escolher máquina'
                                : 'Alterar máquina',
                          ),
                        ],
                      ),
                    ),
                    if (widget.exercise.stationId != null)
                      const PopupMenuItem(
                        value: 'clear_station',
                        key: WorkoutTestKeys.clearStationMenu,
                        child: Row(
                          children: [
                            Icon(
                              Icons.clear,
                              size: 18,
                              color: Colors.orange,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Remover máquina',
                              style: TextStyle(color: Colors.orange),
                            ),
                          ],
                        ),
                      ),
                  ],
                  if (widget.sessionId != null) ...[
                    const PopupMenuDivider(),
                    const PopupMenuItem(
                      value: 'remove',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: AppColors.error, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Remover',
                            style: TextStyle(color: AppColors.error),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
                child: const Icon(Icons.more_vert, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _buildChipsRow(ref),
          const SizedBox(height: 4),
          //TODO: verificar no back-end pq aqui não está vindo o nome dos musculos e sim um id, pra isso vamos precisar verificar bem provavelmente talvez um log no back-end pra ver o que está passando aqui
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.exercise.muscles,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 14,
                  ),
                ),
              ),
              _buildWeightUnitToggle(ref),
            ],
          ),
          const SizedBox(height: 8),
          // Display notes if present
          if (_notes.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.yellow.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.yellow.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.note, size: 16, color: Colors.yellow.shade700),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _notes,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.yellow.shade900,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),

          // Variation Dropdown
          // Container(
          //   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          //   decoration: BoxDecoration(
          //     color: Colors.grey.shade50,
          //     borderRadius: BorderRadius.circular(8),
          //   ),
          //   child: Row(
          //     children: [
          //       Text(
          //         'Variação: ${widget.exercise.variation}',
          //         style: const TextStyle(fontSize: 14),
          //       ),
          //       const Spacer(),
          //       const Icon(Icons.keyboard_arrow_down),
          //     ],
          //   ),
          // ),
          // const SizedBox(height: 16),

          // Add series button (shows rows when _series > 0)
          if (_isSuggestionExpanded &&
              _suggestion != null &&
              _suggestion!.hasData)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: QuickFillChips(
                baseWeight: _suggestion!.suggestedWeight,
                onWeightSelected: _applyWeightToAllPendingSeries,
              ),
            ),
          //TODO: verificar no back-end pq aqui não está vindo o nome dos musculos e sim um id, pra isso vamos precisar verificar bem provavelmente talvez um log no back-end pra ver o que está passando aqui
          TechniqueBlockList(
            blocks: _blocks,
            focusedFlatIndex: _focusedSeriesIndex(ref),
            weight: _weight,
            reps: _reps,
            weightUnit: _weightUnit,
            onBlocksChanged: (blocks) {
              setState(() => _setBlocks(blocks));
              _updateExercise();
            },
            onSeriesRowInteract: (rowIndex) {
              ref
                  .read(workoutFooterFocusProvider.notifier)
                  .state = WorkoutFooterFocus(
                exerciseId: widget.exercise.id,
                seriesIndex: rowIndex,
              );
            },
            onToggleDone: (_, _) {},
          ),
          DashedActionButton(
            onPressed: () {
              setState(() {
                _blocks = TechniqueBlockMapper.appendExerciseSeries(
                  _blocks,
                  weight: _weight,
                  reps: _reps,
                );
                _syncSeriesCount();
              });
              _updateExercise();
            },
            icon: Icons.add_rounded,
            label: 'Adicionar série',
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _showObservationsModal,
            child: Container(
              height: ExerciseCardStyles.fieldHeight,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: ExerciseCardStyles.fieldBoxDecoration(context: context),
              child: Row(
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    size: 18,
                    color: ExerciseCardStyles.resolvedLabelMuted(context),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _notes.isEmpty ? 'Adicionar observação' : _notes,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: _notes.isEmpty
                            ? ExerciseCardStyles.resolvedLabelMuted(context)
                            : ExerciseCardStyles.resolvedTextPrimary(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }

  int? _focusedSeriesIndex(WidgetRef ref) {
    final focus = ref.watch(workoutFooterFocusProvider);
    if (focus.exerciseId != widget.exercise.id) return null;
    return focus.seriesIndex;
  }

  Widget _buildChipsRow(WidgetRef ref) {
    final historyKey = ExerciseQueryKey(
      widget.exercise.movementId,
      widget.exercise.stationId,
    );
    final historyAsync = ref.watch(exerciseLastSetsProvider(historyKey));
    final history = historyAsync.asData?.value;

    return Row(
      children: [
        ExerciseHistoryChip(
          historyAsync: historyAsync,
          onTap: history != null && history.hasHistory
              ? () => showExerciseHistoryModal(
                  context,
                  history: history,
                  exerciseName: widget.exercise.name.toTitleCase(),
                )
              : null,
        ),
        const SizedBox(width: 8),
        // 012: chip somente com estação selecionada — sem CTA "Escolher
        // máquina" quando stationId == null (a escolha vive no menu ⋮).
        if (_stationGateActive(ref) && widget.exercise.stationId != null) ...[
          StationContextChip(
            exercise: widget.exercise,
            onStation: _applyStation,
          ),
          const SizedBox(width: 8),
        ],
        AiSuggestionChip(isLoading: _isSuggestionLoading, onTap: _onAiChipTap),
      ],
    );
  }

  Future<void> _onAiChipTap() async {
    setState(() {
      _isSuggestionLoading = true;
      _isSuggestionExpanded = false;
    });
    try {
      final result = await ref.read(
        exerciseSuggestionProvider(
          ExerciseQueryKey(
            widget.exercise.movementId,
            widget.exercise.stationId,
          ),
        ).future,
      );
      if (mounted) {
        setState(() {
          _suggestion = result;
          _isSuggestionLoading = false;
          _isSuggestionExpanded = result.hasData;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isSuggestionLoading = false);
      }
    }
  }

  void _applyWeightToAllPendingSeries(double weight) {
    final weightStr = weight % 1 == 0
        ? weight.toInt().toString()
        : weight.toStringAsFixed(1);

    final updatedBlocks = _blocks.map((block) {
      return block.copyWith(
        entries: block.entries
            .map((e) => e.done ? e : e.copyWith(weight: weightStr))
            .toList(),
      );
    }).toList();

    setState(() {
      _blocks = updatedBlocks;
      _weight = weightStr;
      _isSuggestionExpanded = false;
    });
    _updateExercise();
  }

  Widget _buildWeightUnitToggle(WidgetRef ref) {
    final unit = _weightUnit;
    return GestureDetector(
      onTap: () {
        final newUnit = unit.next;
        setState(() => _weightUnit = newUnit);
        ref
            .read(workoutDayExercisesProvider.notifier)
            .updateExercise(
              widget.exercise.id,
              widget.exercise.copyWith(weightUnit: newUnit),
            );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).colorScheme.outline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: WeightUnit.values.expand((u) {
            return [
              Text(
                u.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: unit == u ? FontWeight.w600 : FontWeight.normal,
                  color: unit == u
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              if (u != WeightUnit.values.last)
                Text(
                  ' / ',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
            ];
          }).toList(),
        ),
      ),
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'edit':
        _showEditOptions();
        break;
      case 'choose_station':
        openStationPicker(
          context: context,
          ref: ref,
          exerciseId: widget.exercise.movementId,
          onStation: _applyStation,
        );
        break;
      case 'clear_station':
        _applyStation(null, null);
        break;
      case 'remove':
        if (widget.sessionId != null) {
          _showRemoveConfirmation();
        }
        break;
    }
  }

  void _showEditOptions() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(Icons.edit, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Editar ${widget.exercise.name.toTitleCase()}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Opções de edição
            _buildEditOption(
              icon: Icons.settings,
              title: 'Configurações Avançadas',
              subtitle: 'RIR, variação e observações',
              onTap: () {
                Navigator.pop(context);
                _editAdvanced();
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildEditOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
        child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  void _showObservationsModal() {
    final notesController = TextEditingController(text: _notes);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
          ),
        ),
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(
                    Icons.edit_note,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Observações',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Notes TextField
              TextField(
                controller: notesController,
                maxLines: 4,
                minLines: 3,
                decoration: InputDecoration(
                  hintText:
                      'Ex: Exercício dificultoso, tentar peso menor na próxima vez',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  labelText: 'Observações',
                  labelStyle: const TextStyle(fontSize: 14),
                ),
              ),
              const SizedBox(height: 20),
              // Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      setState(() => _notes = notesController.text);
                      _updateExercise();
                      Navigator.pop(context);
                      showWorkoutUiFeedback(
                        ref,
                        WorkoutUiFeedbackMessage.success(
                          title: 'Observações',
                          message: 'Observações salvas!',
                        ),
                      );
                    },
                    child: const Text('Salvar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _editAdvanced() {
    _showObservationsModal();
  }

  void _showRemoveConfirmation() {
    final mode = ref.read(workoutScreenModeProvider);
    String message;
    if (mode == WorkoutScreenMode.template) {
      message =
          'Tem certeza que deseja remover "${widget.exercise.name.toTitleCase()}" do plano deste dia?';
    } else if (mode == WorkoutScreenMode.execution) {
      message =
          'Tem certeza que deseja remover "${widget.exercise.name.toTitleCase()}" desta execução?\n\nObservação: isso remove apenas deste treino. Para remover do planejamento (template), edite a sessão correspondente em "Sessões".';
    } else if (mode == WorkoutScreenMode.editing) {
      message =
          'Tem certeza que deseja remover "${widget.exercise.name.toTitleCase()}" deste treino registrado?\n\nObservação: isso remove apenas deste treino registrado. Para remover do planejamento (template), edite a sessão correspondente em "Sessões".';
    } else {
      message =
          'Tem certeza que deseja remover "${widget.exercise.name.toTitleCase()}"?';
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.warning),
            const SizedBox(width: 12),
            const Text('Remover Exercício'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.error.withValues(alpha: 0.35)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: AppColors.error,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Esta ação não pode ser desfeita.',
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _removeExercise();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
  }

  Future<void> _removeExercise() async {
    if (widget.sessionId == null) return;
    final mode = ref.read(workoutScreenModeProvider);

    try {
      await ref
          .read(workoutDayExercisesProvider.notifier)
          .removeExerciseFromSession(widget.sessionId!, widget.exercise.id);

      String successMessage;
      if (mode == WorkoutScreenMode.execution) {
        successMessage =
            'Exercício removido deste treino. Para remover do planejamento, edite a sessão correspondente em "Sessões".';
      } else if (mode == WorkoutScreenMode.editing) {
        successMessage =
            'Exercício removido deste treino registrado com sucesso. Para remover do planejamento, edite a sessão correspondente em "Sessões".';
      } else if (mode == WorkoutScreenMode.template) {
        successMessage = 'Exercício removido do plano deste dia.';
      } else {
        successMessage = 'Exercício removido com sucesso.';
      }

      showWorkoutUiFeedback(
        ref,
        WorkoutUiFeedbackMessage.success(
          title: 'Exercício removido',
          message: successMessage,
        ),
      );
    } catch (e) {
      showWorkoutUiFeedback(
        ref,
        WorkoutUiFeedbackMessage.error(
          title: 'Erro ao remover',
          message: 'Erro ao remover exercício: $e',
        ),
      );
    }
  }

  /// 012: gate único de elegibilidade de máquina — mesma regra de antes
  /// (fora do modo template && equipamento exige estação). Usado pelo menu
  /// e pela fileira de chips.
  bool _stationGateActive(WidgetRef ref) {
    final mode = ref.watch(workoutScreenModeProvider);
    if (mode == WorkoutScreenMode.template) return false;
    return stationEquipmentRequiresStation(widget.exercise.equipmentName);
  }

  void _applyStation(String? stationId, String? stationNickname) {
    final updated = TechniqueBlockMapper.withBlocks(
      widget.exercise.copyWith(
        series: _series,
        reps: _reps,
        weight: _weight,
        rir: _rir,
        restTime: _restTime,
        notes: _notes.isEmpty ? null : _notes,
        stationId: stationId,
        stationNickname: stationNickname,
      ),
      _blocks,
    );
    _pushExercise(updated);
  }

  // Atualiza o exercício localmente no provider com os valores actuais.
  // Não persiste no backend aqui — isso acontece apenas ao finalizar o treino.
  void _updateExercise() {
    final updated = TechniqueBlockMapper.withBlocks(
      widget.exercise.copyWith(
        series: _series,
        reps: _reps,
        weight: _weight,
        rir: _rir,
        restTime: _restTime,
        notes: _notes.isEmpty ? null : _notes,
      ),
      _blocks,
    );

    _pushExercise(updated);
  }

  void _pushExercise(WorkoutExercise updated) {
    // 012: notifica portadores que renderizam o card de forma controlada
    // (callback opcional da API pública; callers atuais não passam).
    widget.onExerciseUpdated?.call(updated);
    final mode = ref.read(workoutScreenModeProvider);
    final notifier = ref.read(workoutDayExercisesProvider.notifier);

    try {
      if (mode == WorkoutScreenMode.execution) {
        notifier.updateExerciseExecution(widget.exercise.id, updated);
      } else if (mode == WorkoutScreenMode.template) {
        notifier.updateExerciseTemplate(widget.exercise.id, updated);
      } else if (mode == WorkoutScreenMode.editing) {
        notifier.updateExerciseLog(widget.exercise.id, updated);
      } else {
        // Fallback para compatibilidade se modo não foi definido
        notifier.updateExercise(widget.exercise.id, updated);
      }
    } catch (e) {
      debugPrint(
        '[ExerciseCard._updateExercise] Erro ao atualizar exercício: $e',
      );
      // Mesmo com erro, tenta atualizar com o método legado para não bloquear UI
      notifier.updateExercise(widget.exercise.id, updated);
    }
  }
}
