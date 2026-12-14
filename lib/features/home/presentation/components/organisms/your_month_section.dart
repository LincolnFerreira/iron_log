import 'package:flutter/material.dart';
import 'package:iron_log/features/home/presentation/components/atoms/metric_card.dart';

/// Linha do mês: só treinos e séries já conhecidos. Sem meta.
class YourMonthSection extends StatelessWidget {
  final int workoutsCompleted;
  final int totalSeries;

  const YourMonthSection({
    super.key,
    required this.workoutsCompleted,
    required this.totalSeries,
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
          ],
        ),
      ],
    );
  }
}
