import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iron_log/features/exercise_evolution/domain/exercise_evolution.dart';
import 'package:iron_log/features/exercise_evolution/presentation/providers/exercise_evolution_provider.dart';
import 'package:iron_log/features/exercise_evolution/presentation/providers/exercise_load_guidance_provider.dart';
import 'package:iron_log/features/exercise_evolution/presentation/providers/exercise_load_rule_provider.dart';
import 'package:iron_log/features/exercise_evolution/presentation/widgets/load_guidance_card.dart';
import 'package:iron_log/features/exercise_evolution/presentation/widgets/load_guidance_chip.dart';
import 'package:iron_log/features/exercise_evolution/presentation/widgets/load_rule_sheet.dart';

class ExerciseEvolutionPage extends ConsumerWidget {
  const ExerciseEvolutionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setsAsync = ref.watch(exerciseEvolutionSetsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Evolução')),
      body: setsAsync.when(
        loading: () => const _SessionSkeleton(),
        error: (error, _) => _Message(
          text: 'Não foi possível carregar a evolução.',
          action: 'Tentar novamente',
          onPressed: () => ref.invalidate(exerciseEvolutionSetsProvider),
        ),
        data: (sets) {
          final sessions = evolutionSessionSummaries(sets);
          if (sessions.isEmpty) {
            return const _Message(
              text: 'Ainda não há série de trabalho registrada para comparar.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            itemCount: sessions.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final session = sessions[index];
              final count = session.exerciseCount;
              return _EvolutionTile(
                title: session.name,
                subtitle:
                    '${_day(session.lastPerformed)} · $count exercício${count == 1 ? '' : 's'}',
                onTap: () => context.push(
                  '/history/evolution/${Uri.encodeComponent(session.id)}',
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class ExerciseEvolutionExercisesPage extends ConsumerWidget {
  const ExerciseEvolutionExercisesPage({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setsAsync = ref.watch(exerciseEvolutionSetsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Exercícios')),
      body: setsAsync.when(
        loading: () => const _SessionSkeleton(),
        error: (error, _) => _Message(
          text: 'Não foi possível carregar a evolução.',
          action: 'Tentar novamente',
          onPressed: () => ref.invalidate(exerciseEvolutionSetsProvider),
        ),
        data: (sets) {
          final sessions = evolutionSessionSummaries(sets);
          final session = sessions.where((item) => item.id == sessionId).firstOrNull;
          final exercises = evolutionExerciseSummaries(sets, sessionId);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (session != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Text(
                    session.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              Expanded(
                child: exercises.isEmpty
                    ? const _Message(
                        text: 'Essa sessão ainda não tem série de trabalho.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                        itemCount: exercises.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final exercise = exercises[index];
                          return _EvolutionTile(
                            title: exercise.name,
                            subtitle: _exerciseSubtitle(exercise),
                            badge: _LoadGuidanceBadge(
                              sessionId: sessionId,
                              exerciseId: exercise.id,
                            ),
                            onTap: () => context.push(
                              '/history/evolution/${Uri.encodeComponent(sessionId)}/${Uri.encodeComponent(exercise.id)}',
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ExerciseEvolutionChartPage extends ConsumerStatefulWidget {
  const ExerciseEvolutionChartPage({
    super.key,
    required this.sessionId,
    required this.exerciseId,
  });

  final String sessionId;
  final String exerciseId;

  @override
  ConsumerState<ExerciseEvolutionChartPage> createState() =>
      _ExerciseEvolutionChartPageState();
}

class _ExerciseEvolutionChartPageState
    extends ConsumerState<ExerciseEvolutionChartPage> {
  String? _trackKey;

  @override
  Widget build(BuildContext context) {
    final setsAsync = ref.watch(exerciseEvolutionSetsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Evolução')),
      body: setsAsync.when(
        loading: () => const _SessionSkeleton(),
        error: (error, _) => _Message(
          text: 'Não foi possível carregar a evolução.',
          action: 'Tentar novamente',
          onPressed: () => ref.invalidate(exerciseEvolutionSetsProvider),
        ),
        data: (sets) {
          final tracks = evolutionTracks(
            sets,
            widget.sessionId,
            widget.exerciseId,
          );
          if (tracks.isEmpty) {
            return const _Message(
              text: 'Esse exercício só tem aquecimento ou preparação.',
            );
          }
          final track =
              tracks.where((item) => item.key == _trackKey).firstOrNull ??
              tracks.first;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(
                track.series.exerciseName,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              if (tracks.length == 1)
                Text(
                  trackTitle(track),
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              else
                _TrackChooser(
                  tracks: tracks,
                  selectedKey: track.key,
                  onSelected: (key) => setState(() => _trackKey = key),
                ),
              const SizedBox(height: 16),
              _Summary(series: track.series),
              const SizedBox(height: 16),
              _LoadGuidanceSlot(
                sessionId: widget.sessionId,
                exerciseId: widget.exerciseId,
              ),
              const SizedBox(height: 16),
              if (track.series.points.length >= 2)
                _EvolutionChart(series: track.series),
              const SizedBox(height: 16),
              _PointList(series: track.series),
            ],
          );
        },
      ),
    );
  }
}

class _TrackChooser extends StatelessWidget {
  const _TrackChooser({
    required this.tracks,
    required this.selectedKey,
    required this.onSelected,
  });

  final List<EvolutionTrack> tracks;
  final String selectedKey;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Como foi feito',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Como foi feito', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in tracks)
                ChoiceChip(
                  label: Text(
                    trackTitle(item),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  selected: item.key == selectedKey,
                  onSelected: (_) => onSelected(item.key),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EvolutionTile extends StatelessWidget {
  const _EvolutionTile({
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        minTileHeight: 56,
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (badge != null) ...[badge!, const SizedBox(width: 8)],
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

/// Chip de sugestão na lista de exercícios. Sem histórico, não ocupa espaço.
class _LoadGuidanceBadge extends ConsumerWidget {
  const _LoadGuidanceBadge({required this.sessionId, required this.exerciseId});

  final String sessionId;
  final String exerciseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guidance = ref
        .watch(exerciseLoadGuidanceProvider((sessionId, exerciseId)))
        .value;
    if (guidance == null) return const SizedBox.shrink();
    return LoadGuidanceChip(guidance: guidance);
  }
}

/// Card de sugestão na tela de gráfico, entre o resumo e o gráfico.
class _LoadGuidanceSlot extends ConsumerWidget {
  const _LoadGuidanceSlot({required this.sessionId, required this.exerciseId});

  final String sessionId;
  final String exerciseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (sessionId, exerciseId);
    final guidance = ref.watch(exerciseLoadGuidanceProvider(key)).value;
    final rule = ref.watch(exerciseLoadRuleProvider(key)).value;
    if (guidance == null) return const SizedBox.shrink();
    return LoadGuidanceCard(
      guidance: guidance,
      rule: rule,
      onConfigure: () => showLoadRuleSheet(
        context,
        sessionId: sessionId,
        exerciseId: exerciseId,
        current: rule,
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.series});

  final ExerciseEvolutionSeries series;

  @override
  Widget build(BuildContext context) {
    final last = series.last;
    final unit = series.weightUnit;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            _Stat(label: 'Melhor carga', value: _load(series.bestWeight, unit)),
            _Stat(
              label: 'Desde o início',
              value:
                  '${_signedLoad(series.weightDelta, unit)} · ${_signedReps(series.repsDelta)}',
            ),
            _Stat(
              label: 'Último treino',
              value:
                  '${_day(last.date)} · ${_load(last.weight, unit)} × ${last.reps}',
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _EvolutionChart extends StatelessWidget {
  const _EvolutionChart({required this.series});

  final ExerciseEvolutionSeries series;

  @override
  Widget build(BuildContext context) {
    final points = series.points;
    final weights = points.map((point) => point.weight).toList();
    final minW = weights.reduce((a, b) => a < b ? a : b);
    final maxW = weights.reduce((a, b) => a > b ? a : b);
    final span = (maxW - minW).abs() < 0.01 ? 1.0 : maxW - minW;
    final chartMin = minW - span * 0.2;
    final chartMax = maxW + span * 0.2;
    final color = Theme.of(context).colorScheme.primary;
    final labelStyle = Theme.of(context).textTheme.labelSmall;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 16, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 8),
              child: Text(
                'Carga (${series.weightUnit})',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            SizedBox(
              height: 220,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 40,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_compact(chartMax), style: labelStyle),
                        Text(series.weightUnit, style: labelStyle),
                        Text(_compact(chartMin), style: labelStyle),
                      ],
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final width = math.max(
                          constraints.maxWidth,
                          points.length * 72.0,
                        );
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: width,
                            height: 220,
                            child: LineChart(
                              LineChartData(
                                minX: -0.65,
                                maxX: (points.length - 1) + 0.65,
                                minY: chartMin,
                                maxY: chartMax,
                                gridData: const FlGridData(show: true),
                                lineTouchData: LineTouchData(
                                  touchTooltipData: LineTouchTooltipData(
                                    getTooltipItems: (spots) {
                                      return [
                                        for (final spot in spots)
                                          LineTooltipItem(
                                            '${_day(points[spot.x.toInt()].date)}\n'
                                            '${_load(points[spot.x.toInt()].weight, series.weightUnit)}'
                                            ' × ${points[spot.x.toInt()].reps}',
                                            TextStyle(
                                              color: color,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                      ];
                                    },
                                  ),
                                ),
                                titlesData: FlTitlesData(
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  leftTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      interval: 1,
                                      getTitlesWidget: (value, meta) {
                                        final index = value.round();
                                        if (index < 0 ||
                                            index >= points.length ||
                                            (value - index).abs() > 0.01) {
                                          return const SizedBox.shrink();
                                        }
                                        return Padding(
                                          padding: const EdgeInsets.only(top: 6),
                                          child: Text(
                                            _day(points[index].date),
                                            style: labelStyle,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                borderData: FlBorderData(show: false),
                                lineBarsData: [
                                  LineChartBarData(
                                    spots: [
                                      for (var i = 0; i < points.length; i++)
                                        FlSpot(i.toDouble(), points[i].weight),
                                    ],
                                    color: color,
                                    barWidth: 3,
                                    dotData: const FlDotData(show: true),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PointList extends StatelessWidget {
  const _PointList({required this.series});

  final ExerciseEvolutionSeries series;

  @override
  Widget build(BuildContext context) {
    final points = series.points.reversed.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Pontos', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        for (final point in points)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(_day(point.date)),
            trailing: Text(
              '${_load(point.weight, series.weightUnit)} × ${point.reps}',
            ),
          ),
      ],
    );
  }
}

class _SessionSkeleton extends StatelessWidget {
  const _SessionSkeleton();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, _) => Container(
        height: 72,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action, this.onPressed});

  final String text;
  final String? action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, textAlign: TextAlign.center),
            if (action != null) ...[
              const SizedBox(height: 12),
              TextButton(onPressed: onPressed, child: Text(action!)),
            ],
          ],
        ),
      ),
    );
  }
}

String _exerciseSubtitle(ExerciseSummary exercise) {
  final trend = exercise.weightDelta == 0
      ? 'igual'
      : exercise.weightDelta > 0
      ? 'subiu ${_signedLoad(exercise.weightDelta, exercise.weightUnit)}'
      : 'caiu ${_signedLoad(exercise.weightDelta.abs(), exercise.weightUnit)}';
  final ways = exercise.trackCount > 1
      ? ' · ${exercise.trackCount} formas'
      : '';
  return '${_day(exercise.lastDate)} · ${_load(exercise.lastWeight, exercise.weightUnit)} × ${exercise.lastReps} · $trend$ways';
}

String _day(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month';
}

String _load(double weight, String unit) {
  final text = weight == weight.roundToDouble()
      ? weight.toStringAsFixed(0)
      : weight.toStringAsFixed(1);
  return '$text $unit';
}

String _signedLoad(double weight, String unit) {
  final sign = weight > 0 ? '+' : '';
  return '$sign${_load(weight, unit)}';
}

String _signedReps(int reps) {
  final sign = reps > 0 ? '+' : '';
  return '$sign$reps reps';
}

String _compact(double value) => value.round().toString();
