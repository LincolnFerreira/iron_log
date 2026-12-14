import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iron_log/core/app_colors.dart';
import 'package:iron_log/features/home/presentation/components/molecules/activity_type_selection_sheet.dart';
import 'package:iron_log/features/home/presentation/providers/rest_day_toggle_provider.dart';
import 'package:iron_log/features/home/presentation/providers/workout_calendar_provider.dart';

/// Mini calendário horizontal dos últimos 14 dias com scroll.
/// - Verde   → dia com treino registrado
/// - Azul    → hoje
/// - Laranja → dia de descanso intencional (marcado pelo usuário)
/// - Cinza   → dia sem registro (toque para marcar como descanso)
class MiniCalendarStrip extends ConsumerStatefulWidget {
  const MiniCalendarStrip({super.key});

  @override
  ConsumerState<MiniCalendarStrip> createState() => _MiniCalendarStripState();
}

class _MiniCalendarStripState extends ConsumerState<MiniCalendarStrip> {
  static const int _days = 15;
  // item width increased for better touch target and readability
  static const double _itemWidth = 72.0;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Scroll to the end (today) after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        // center the `today` item (index 7 in a 15-days window)
        final todayIndex = 7; // 7 days before + today + 7 after
        final viewportWidth = _scrollController.position.viewportDimension;
        final targetOffset =
            _itemWidth * todayIndex - (viewportWidth - _itemWidth) / 2;
        final min = _scrollController.position.minScrollExtent;
        final max = _scrollController.position.maxScrollExtent;
        final clamped = targetOffset.clamp(min, max);
        _scrollController.jumpTo(clamped);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _todayTitle(DateTime today) {
    const weekdays = ['SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SAB', 'DOM'];
    const months = [
      'JANEIRO',
      'FEVEREIRO',
      'MARÇO',
      'ABRIL',
      'MAIO',
      'JUNHO',
      'JULHO',
      'AGOSTO',
      'SETEMBRO',
      'OUTUBRO',
      'NOVEMBRO',
      'DEZEMBRO',
    ];
    return '${weekdays[today.weekday - 1]} • ${today.day} DE ${months[today.month - 1]}';
  }

  String _isoDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _onDayTap(DateTime date, bool hasWorkout, bool isRestDay) async {
    final today = DateTime.now();
    // Disallow taps on future days
    if (date.isAfter(DateTime(today.year, today.month, today.day))) return;

    final isoDate = _isoDate(date);

    // If the day is a rest-only day (no workout record), allow removing rest
    if (isRestDay && !hasWorkout) {
      // Existing rest day: show confirmation to remove
      final confirm = await showModalBottomSheet<bool>(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (_) => _RestDaySheet(date: date, label: 'Remover descanso?'),
      );
      if (confirm == true && mounted) {
        ref.read(restDayToggleProvider(isoDate).future);
      }
    } else {
      // If already has a workout (or not), open selection/edit flow so user can
      // create or edit the activity (allows correcting wrong entries).
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (_) => ActivityTypeSelectionSheet(selectedDate: date),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final workoutDates = ref.watch(workoutCalendarDatesProvider);
    final restDates = ref.watch(restDaysProvider);
    final typeMap = ref.watch(workoutCalendarTypeProvider);
    final theme = Theme.of(context);
    final today = DateTime.now();
    // weekday: 1=Mon..7=Sun  →  Sunday is 7, mapped to index 0 below
    const dayLabels = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
            Text(
          _todayTitle(today),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 118,
          child: ListView.builder(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            itemCount: _days,
            itemExtent: _itemWidth,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, i) {
              // show 7 days before today, today in the middle, 7 days after
              final startDate = today.subtract(const Duration(days: 7));
              final date = startDate.add(Duration(days: i));
              final isoDate = _isoDate(date);
              final isToday =
                  date.year == today.year &&
                  date.month == today.month &&
                  date.day == today.day;
              final dayType = typeMap[isoDate];
              final names = ref.watch(workoutDayLabelsProvider)[isoDate] ?? [];
              final hasWorkout =
                  dayType != null || workoutDates.contains(isoDate);
              final isRest = dayType == 'rest' || restDates.contains(isoDate);

              if (kDebugMode) {
                debugPrint(
                  'mini-cal: $isoDate dayType=$dayType hasWorkout=$hasWorkout isRest=$isRest isToday=$isToday',
                );
              }

              final Color circleColor;
              if (isToday) {
                circleColor = AppColors.primaryLight;
              } else if (isRest) {
                circleColor = AppColors.warning;
              } else if (dayType != null) {
                circleColor = dayType == 'training'
                    ? AppColors.success
                    : dayType == 'cardio'
                    ? AppColors.info
                    : dayType == 'rest'
                    ? AppColors.warning
                    : AppColors.success;
              } else if (hasWorkout) {
                circleColor = AppColors.success;
              } else {
                circleColor = Colors.transparent;
              }

              final Color labelColor = isToday
                  ? AppColors.primaryLight
                  : theme.colorScheme.onSurface.withValues(alpha: 0.45);

              final Color numColor = (isToday || hasWorkout || isRest)
                  ? Colors.white
                  : theme.colorScheme.onSurface.withValues(alpha: 0.75);

              return GestureDetector(
                onTap: () => _onDayTap(date, hasWorkout, isRest),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      dayLabels[date.weekday % 7],
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: labelColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: circleColor,
                        shape: BoxShape.circle,
                        border: !isToday && !hasWorkout && !isRest
                            ? Border.all(
                                color: theme.colorScheme.outline.withValues(
                                  alpha: 0.15,
                                ),
                                width: 1,
                              )
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          '${date.day}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: numColor,
                            fontWeight: isToday
                                ? FontWeight.w800
                                : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    if (names.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        names.join('\n'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 9,
                          height: 1.1,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: _buildLegend(theme),
        ),
      ],
    );
  }

  Widget _legendItem(Color color, String label, TextStyle? style) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: style),
      ],
    );
  }

  Widget _buildLegend(ThemeData theme) {
    final labelStyle = theme.textTheme.bodySmall?.copyWith(fontSize: 12);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _legendItem(AppColors.success, 'Treino', labelStyle),
        _legendItem(AppColors.info, 'Cardio', labelStyle),
        _legendItem(AppColors.warning, 'Descanso', labelStyle),
      ],
    );
  }
}

class _RestDaySheet extends StatelessWidget {
  final DateTime date;
  final String label;

  const _RestDaySheet({required this.date, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const months = [
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ];
    final dateStr = '${date.day} de ${months[date.month - 1]}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.outline.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(dateStr, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancelar'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Confirmar'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
