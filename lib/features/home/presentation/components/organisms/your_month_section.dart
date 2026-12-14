import 'package:flutter/material.dart';
import 'package:iron_log/features/home/presentation/components/atoms/metric_card.dart';

/// Mês: treinos, séries e rotinas. Sem meta enquanto a pessoa não definir um alvo.
class YourMonthSection extends StatelessWidget {
  final int workoutsCompleted;
  final int totalSeries;
  final int totalRoutines;

  const YourMonthSection({
    super.key,
    required this.workoutsCompleted,
    required this.totalSeries,
    required this.totalRoutines,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 16,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SEU MÊS',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade600,
          ),
        ),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: MetricCard(
                value: workoutsCompleted.toString(),
                label: 'Treinos',
              ),
            ),
            Expanded(
              child: MetricCard(
                value: totalSeries.toString(),
                label: 'Séries',
              ),
            ),
            Expanded(
              child: MetricCard(
                value: totalRoutines.toString(),
                label: 'Rotinas',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
