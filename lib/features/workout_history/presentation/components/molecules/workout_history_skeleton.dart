import 'package:flutter/material.dart';
import 'package:iron_log/features/home/presentation/components/atoms/workout_loading_card.dart';

/// Skeleton version of [WorkoutHistoryCard].
class WorkoutHistorySkeletonCard extends StatelessWidget {
  const WorkoutHistorySkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: ListSkeletonCard(),
    );
  }
}

/// Wrapper that applies animated shimmer from `Skeleton`.
class WorkoutHistorySkeleton extends StatelessWidget {
  const WorkoutHistorySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeleton(child: WorkoutHistorySkeletonCard());
  }
}
