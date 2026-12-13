import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iron_log/core/app_colors.dart';
import 'package:iron_log/features/exercise_evolution/domain/exercise_evolution.dart';
import 'package:iron_log/features/exercise_evolution/presentation/providers/exercise_evolution_provider.dart';

class ExerciseEvolutionPage extends ConsumerStatefulWidget {
  const ExerciseEvolutionPage({super.key});

  @override
  ConsumerState<ExerciseEvolutionPage> createState() =>
      _ExerciseEvolutionPageState();
}

class _ExerciseEvolutionPageState extends ConsumerState<ExerciseEvolutionPage> {
  String? _exerciseId;

  @override
  Widget build(BuildContext context) {
    final setsAsync = ref.watch(exerciseEvolutionSetsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Evolução')),
      body: setsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _Message(
          text: 'Não foi possível carregar a evolução.',
          action: 'Tentar novamente',
          onPressed: () => ref.invalidate(exerciseEvolutionSetsProvider),
        ),
        data: (sets) {
          final options = evolutionExercises(sets);
          if (options.isEmpty) {
            return const _Message(
              text: 'Ainda não há série registrada para comparar.',
            );
          }
          final selected = options.any((option) => option.id == _exerciseId)
              ? _exerciseId!
              : options.first.id;
          final series = evolutionForExercise(sets, selected);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              DropdownButtonFormField<String>(
                initialValue: selected,
                decoration: const InputDecoration(
                  labelText: 'Exercício',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final option in options)
                    DropdownMenuItem(value: option.id, child: Text(option.name)),
                ],
                onChanged: (value) => setState(() => _exerciseId = value),
              ),
              const SizedBox(height: 16),
              if (series == null)
                const _Message(
                  text: 'Esse exercício só tem aquecimento ou preparação.',
                )
              else ...[
                _SummaryRow(series: series),
                const SizedBox(height: 16),
                _EvolutionChart(series: series),
                if (series.ignoredDays > 0) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${series.ignoredDays} dia${series.ignoredDays == 1 ? '' : 's'} '
                    'em outra unidade ficaram de fora deste gráfico.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.series});

  final ExerciseEvolutionSeries series;

  @override
  Widget build(BuildContext context) {
    final last = series.last;
    final unit = series.weightUnit;
    return Row(
      children: [
        Expanded(
          child: _Card(
            label: 'Melhor carga',
            value: _load(series.bestWeight, unit),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _Card(
            label: 'Desde o início',
            value: '${_signedLoad(series.weightDelta, unit)}\n'
                '${_signedReps(series.repsDelta)}',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _Card(
            label: 'Último treino',
            value: '${_day(last.date)}\n${_load(last.weight, unit)} × ${last.reps}',
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.labelSmall),
            const SizedBox(height: 6),
            Text(value, style: theme.textTheme.titleSmall),
          ],
        ),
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
    final reps = points.map((point) => point.reps.toDouble()).toList();
    final minW = weights.reduce((a, b) => a < b ? a : b);
    final maxW = weights.reduce((a, b) => a > b ? a : b);
    final minR = reps.reduce((a, b) => a < b ? a : b);
    final maxR = reps.reduce((a, b) => a > b ? a : b);
    final weightSpan = (maxW - minW).abs() < 0.01 ? 1.0 : maxW - minW;
    final repsSpan = (maxR - minR).abs() < 0.01 ? 1.0 : maxR - minR;
    final chartMin = minW - weightSpan * 0.2;
    final chartMax = maxW + weightSpan * 0.2;
    final chartSpan = chartMax - chartMin;

    double repsY(double value) {
      return chartMin + ((value - minR) / repsSpan) * chartSpan * 0.85;
    }

    double weightFromRepsY(double y) {
      return minR + ((y - chartMin) / (chartSpan * 0.85)) * repsSpan;
    }

    final weightColor = Theme.of(context).colorScheme.primary;
    const repsColor = AppColors.success;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 20, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 8),
              child: Text(
                'Carga e repetição',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            SizedBox(
              height: 240,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: (points.length - 1).toDouble(),
                  minY: chartMin,
                  maxY: chartMax,
                  gridData: const FlGridData(show: true),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (spots) {
                        return [
                          for (final spot in spots)
                            LineTooltipItem(
                              spot.barIndex == 0
                                  ? '${_day(points[spot.x.toInt()].date)}\n'
                                      '${_load(points[spot.x.toInt()].weight, series.weightUnit)}'
                                  : '${points[spot.x.toInt()].reps} reps',
                              TextStyle(
                                color: spot.barIndex == 0
                                    ? weightColor
                                    : repsColor,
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
                    leftTitles: AxisTitles(
                      axisNameWidget: Text(series.weightUnit),
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 36,
                        getTitlesWidget: (value, meta) => Text(
                          _compact(value),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ),
                    ),
                    rightTitles: AxisTitles(
                      axisNameWidget: const Text('reps'),
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          final real = weightFromRepsY(value);
                          return Text(
                            real.round().toString(),
                            style: Theme.of(context).textTheme.labelSmall,
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: points.length <= 1
                            ? 1
                            : (points.length - 1).toDouble(),
                        getTitlesWidget: (value, meta) {
                          final index = value.round();
                          if (index < 0 || index >= points.length) {
                            return const SizedBox.shrink();
                          }
                          if (points.length > 2 &&
                              index != 0 &&
                              index != points.length - 1) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              _day(points[index].date),
                              style: Theme.of(context).textTheme.labelSmall,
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
                      color: weightColor,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                    ),
                    LineChartBarData(
                      spots: [
                        for (var i = 0; i < points.length; i++)
                          FlSpot(i.toDouble(), repsY(points[i].reps.toDouble())),
                      ],
                      color: repsColor,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  _Legend(color: weightColor, label: 'Carga (${series.weightUnit})'),
                  const SizedBox(width: 16),
                  const _Legend(color: repsColor, label: 'Repetições'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 3, color: color),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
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

String _compact(double value) {
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return value.toStringAsFixed(0);
}
