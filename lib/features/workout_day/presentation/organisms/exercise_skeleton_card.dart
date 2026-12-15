import 'package:flutter/material.dart';
import 'package:iron_log/features/home/presentation/components/atoms/workout_loading_card.dart';

/// List-row placeholder in the same card as Medicina Direta's patient list
/// and schedule: flat surface, 8px radius, 0.4px grey border, no shadow.
class ExerciseSkeletonCard extends StatelessWidget {
  const ExerciseSkeletonCard({super.key});

  @override
  Widget build(BuildContext context) => const ListSkeletonCard();
}

/// Convenience wrapper that applies the animated `Skeleton` shader.
class ExerciseSkeleton extends StatelessWidget {
  const ExerciseSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeleton(child: ExerciseSkeletonCard());
  }
}
