import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:iron_log/core/network/connectivity_utils.dart';
import 'package:iron_log/core/providers/sync_providers.dart';
import 'package:iron_log/features/auth/auth.dart';
import 'package:iron_log/features/home/data/home_local_memory.dart';
import 'package:iron_log/features/home/domain/entities/home_metrics.dart';
import 'package:iron_log/features/home/domain/home_month.dart';
import 'package:iron_log/features/home/domain/home_session.dart';
import 'package:iron_log/features/home/home_providers.dart';
import 'package:iron_log/features/home/presentation/providers/home_state.dart';
import 'package:iron_log/features/routines/domain/entities/routine.dart';
import 'package:iron_log/features/routines/domain/usecases/routine_usecases.dart';
import 'package:iron_log/features/routines/presentation/providers/routine_provider.dart';
import 'package:iron_log/features/workout_day/presentation/providers/workout_draft_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_controller.g.dart';

@Riverpod(keepAlive: true)
class HomeController extends _$HomeController {
  bool _initialized = false;

  @override
  HomeState build() {
    Future.microtask(initialize);
    return const HomeState();
  }

  GetRoutinesUseCase get _getRoutinesUseCase =>
      ref.read(getRoutinesUseCaseProvider);

  Connectivity get _connectivity => ref.read(connectivityProvider);

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      await _loadTodaysWorkout();
      _initialized = true;
    } catch (_) {
      rethrow;
    }
  }

  Future<void> _loadTodaysWorkout() async {
    final keepCard = state.todaysRoutine != null;
    try {
      state = state.copyWith(
        isLoading: !keepCard,
        clearError: true,
        clearConnectivityBanner: true,
      );

      final online = await hasLikelyInternet(_connectivity);
      final connectivityBanner = online
          ? null
          : 'Sem conexão. Mostrando treinos salvos neste aparelho.';

      final routines = List<Routine>.from(await _getRoutinesUseCase.execute());

      HomeMetrics? metrics;
      if (online) {
        try {
          metrics = await ref.read(homeRepositoryProvider).fetchMetrics();
        } catch (_) {
          // Métricas são não-críticas
        }
      }

      if (routines.isEmpty) {
        final memory = await _memory();
        final visible = await _visibleMonth(memory, metrics);
        state = state.copyWith(
          isLoading: false,
          clearTodaysRoutine: true,
          clearTodaysSession: true,
          userRoutines: [],
          metrics: visible,
          clearMetrics: visible == null,
          connectivityBanner: online
              ? null
              : 'Sem conexão. Não há treinos salvos neste aparelho. Conecte-se online pelo menos uma vez.',
        );
        return;
      }

      Routine? active;
      for (final r in routines) {
        if (r.isActive) {
          active = r;
          break;
        }
      }
      final todaysRoutine = active ?? routines.first;
      final memory = await _memory();
      final draft = ref.read(activeWorkoutDraftProvider).valueOrNull;
      final manualHere = memory.manualRoutineId == todaysRoutine.id;
      final sessionId = resolveHomeSessionId(
        sessions: [
          for (final session in todaysRoutine.sessions)
            HomeSessionSlot(id: session.id, order: session.order),
        ],
        draftSessionId: draft?.sessionId,
        lastCompletedId: memory.lastCompletedByRoutine[todaysRoutine.id],
        manualSessionId: manualHere ? memory.manualSessionId : null,
        manualDay: manualHere ? memory.manualDay : null,
        today: DateTime.now(),
      );
      Session? todaysSession;
      for (final session in todaysRoutine.sessions) {
        if (session.id == sessionId) todaysSession = session;
      }

      final visible = await _visibleMonth(memory, metrics);
      state = state.copyWith(
        isLoading: false,
        todaysRoutine: todaysRoutine,
        todaysSession: todaysSession,
        userRoutines: routines,
        metrics: visible,
        clearMetrics: visible == null,
        connectivityBanner: connectivityBanner,
      );
    } catch (e) {
      final online = await hasLikelyInternet(_connectivity);
      state = state.copyWith(
        isLoading: false,
        error: online
            ? 'Erro ao carregar treino do dia: $e'
            : 'Sem conexão. Não foi possível carregar treinos salvos.',
        clearConnectivityBanner: true,
      );
    }
  }

  Future<HomeLocalSnapshot> _memory() async {
    final userId = ref.read(authStateProvider).user?.uid;
    if (userId == null) return const HomeLocalSnapshot();
    return HomeLocalMemory(userId).read();
  }

  Future<HomeMetrics?> _visibleMonth(
    HomeLocalSnapshot memory,
    HomeMetrics? remote,
  ) async {
    final userId = ref.read(authStateProvider).user?.uid;
    final now = DateTime.now();
    if (remote != null && userId != null) {
      final saved = HomeMonthSummary(
        year: now.year,
        month: now.month,
        workouts: remote.workoutsCompleted,
        series: remote.totalSeries,
      );
      await HomeLocalMemory(userId).recordMonth(saved);
      return HomeMetrics(
        workoutsCompleted: saved.workouts,
        monthlyGoal: remote.monthlyGoal,
        totalSeries: saved.series,
        totalRoutines: remote.totalRoutines,
      );
    }
    final visible = visibleHomeMonth(memory.month, now);
    if (visible == null) return null;
    return HomeMetrics(
      workoutsCompleted: visible.workouts,
      monthlyGoal: 12,
      totalSeries: visible.series,
      totalRoutines: 0,
    );
  }

  void selectSession(Session session) {
    state = state.copyWith(todaysSession: session);
    final routineId = state.todaysRoutine?.id;
    final userId = ref.read(authStateProvider).user?.uid;
    if (routineId == null || userId == null) return;
    unawaited(
      HomeLocalMemory(userId).recordManual(routineId, session.id, DateTime.now()),
    );
  }

  Future<void> refresh() async {
    await _loadTodaysWorkout();
  }
}

/// Alias de compatibilidade — preferir [homeControllerProvider] em código novo.
final homeProvider = homeControllerProvider;
