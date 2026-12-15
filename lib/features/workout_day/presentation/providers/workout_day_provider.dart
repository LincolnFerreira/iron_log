import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:iron_log/core/providers/sync_providers.dart';
import 'package:iron_log/core/services/http_error_handler.dart';
import 'package:iron_log/features/auth/auth.dart';
import 'package:iron_log/features/routines/presentation/providers/routine_provider.dart';
import 'package:iron_log/features/training_place/training_place_providers.dart';
import 'package:iron_log/features/workout_day/data/datasources/workout_outbox_local_datasource.dart';
import 'package:iron_log/features/workout_day/data/mappers/plan_session_exercises_mapper.dart';
import 'package:iron_log/features/workout_day/data/mappers/workout_draft_snapshot_mapper.dart';
import 'package:iron_log/features/workout_day/data/models/session_exercise_dto.dart';
import 'package:iron_log/features/workout_day/data/models/workout_edit_dto.dart';
import 'package:iron_log/features/workout_day/data/services/workout_log_service.dart';
import 'package:iron_log/features/workout_day/data/workout_local_ids.dart';
import 'package:iron_log/features/workout_day/domain/entities/workout_draft.dart';
import 'package:iron_log/features/workout_day/domain/entities/workout_exercise.dart';
import 'package:iron_log/features/workout_day/domain/enums/workout_screen_mode.dart';
import 'package:iron_log/features/workout_day/domain/mappers/technique_block_mapper.dart';
import 'package:iron_log/features/workout_day/domain/repositories/workout_day_repository.dart';
import 'package:iron_log/features/workout_day/presentation/providers/workout_draft_providers.dart';
import 'package:iron_log/features/workout_day/presentation/providers/workout_timer_provider.dart';
import 'package:iron_log/features/workout_day/workout_day_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'workout_day_provider.g.dart';

final workoutOutboxLocalDataSourceProvider =
    Provider<WorkoutOutboxLocalDataSource>((ref) {
      return WorkoutOutboxLocalDataSource(
        ref.read(driftDatabaseProvider),
        drafts: ref.read(workoutDraftRepositoryProvider),
      );
    });

final workoutLogServiceProvider = Provider<WorkoutLogService>((ref) {
  return WorkoutLogService(
    drafts: ref.read(workoutDraftRepositoryProvider),
  );
});

// Provider para armazenar a duração original de um treino em edição
// Usado para preservar a duração ao mudar a data do treino
final workoutOriginalDurationProvider = StateProvider<Duration?>((ref) => null);

// Foco do assistente no rodapé (exercício + índice da série, 0-based).
// [exerciseId] null = primeiro exercício da lista; [seriesIndex] é limitado ao nº de séries do exercício.
@immutable
class WorkoutFooterFocus {
  const WorkoutFooterFocus({this.exerciseId, this.seriesIndex = 0});

  final String? exerciseId;
  final int seriesIndex;
}

final workoutFooterFocusProvider = StateProvider<WorkoutFooterFocus>(
  (ref) => const WorkoutFooterFocus(),
);

// Provider para rastrear o modo atual da tela de treino
// Diferencia entre template (editando rotina), execution (fazendo treino) e editing (editando log)
final workoutScreenModeProvider = StateProvider<WorkoutScreenMode?>(
  (ref) => null,
);

// Provider para rastrear o ID da sessão de treino ativa durante execution/editing
// Criado ao iniciar treino (execution) ou carregado ao editar (editing)
// Nulo em modo template
final workoutSessionIdProvider = StateProvider<String?>((ref) => null);

class WorkoutDraftExecutionContext {
  const WorkoutDraftExecutionContext({
    required this.workoutStarted,
    this.subtitle,
    this.routineId,
    this.sessionId,
    this.manualDate,
  });

  final bool workoutStarted;
  final String? subtitle;
  final String? routineId;
  final String? sessionId;
  final DateTime? manualDate;
}

@Riverpod(keepAlive: true)
class WorkoutDayExercises extends _$WorkoutDayExercises {
  WorkoutDayRepository get _repository => ref.read(workoutDayRepositoryProvider);

  @override
  AsyncValue<List<WorkoutExercise>> build() => const AsyncValue.loading();

  // Controle para evitar múltiplas chamadas simultâneas
  bool _isLoading = false;
  Timer? _draftSaveDebounce;
  Timer? _memoryUpdateDebounce;
  final Map<String, WorkoutExercise> _pendingExerciseUpdates = {};
  WorkoutDraftExecutionContext? _draftContext;
  DateTime? _draftStartedAt;

  // Carrega sessão específica com exercícios e dados da rotina (via expand)
  Future<void> loadSession(String sessionId, {String? routineId}) async {
    // Evita chamadas duplicadas
    if (_isLoading) {
      if (kDebugMode) {
        print('🚫 Evitando chamada duplicada para sessão: $sessionId');
      }
      return;
    }

    _isLoading = true;
    state = const AsyncValue.loading();

    try {
      if (kDebugMode) {
        print('🔍 Carregando sessão: $sessionId');
      }

      // Usa endpoint direto da sessão que já retorna exercícios e dados da rotina
      final sessionData = await _repository.fetchSession(sessionId);

      // Extrai exercícios da sessão com expand
      final sessionExercises =
          sessionData['exercises'] as List<dynamic>? ?? [];

      // Converte DTOs diretamente para entidades
      final exercises = sessionExercises
          .map(
            (data) => SessionExerciseDto.fromJson(
              data as Map<String, dynamic>,
            ),
          )
          .where((dto) => dto.isActive != false)
          .map((dto) => dto.toEntity())
          .toList();

      // Ordena exercícios por campo "order" para garantir exibição correta
      exercises.sort((a, b) {
        final aOrder = a.order ?? 999;
        final bOrder = b.order ?? 999;
        return aOrder.compareTo(bOrder);
      });

      state = AsyncValue.data(exercises);

      if (kDebugMode) {
        print('✅ Sessão carregada: ${exercises.length} exercícios');
      }
    } catch (e, stackTrace) {
      final fallback = await _tryLoadSessionFromCachedRoutine(
        sessionId: sessionId,
        routineId: routineId,
        error: e,
      );
      if (fallback != null) {
        state = AsyncValue.data(fallback);
        if (kDebugMode) {
          print(
            '✅ Sessão carregada do cache da rotina (offline): ${fallback.length} exercícios',
          );
        }
      } else {
        state = AsyncValue.error(e, stackTrace);
        if (kDebugMode) {
          print('❌ Erro ao carregar sessão: $e');
        }
      }
    } finally {
      _isLoading = false;
    }
  }

  Future<List<WorkoutExercise>?> _tryLoadSessionFromCachedRoutine({
    required String sessionId,
    String? routineId,
    required Object error,
  }) async {
    if (routineId == null || routineId.isEmpty) {
      return null;
    }
    if (!_isOfflineOrUnreachableError(error)) {
      return null;
    }
    try {
      final repo = ref.read(routineRepositoryProvider);
      final routine = await repo.getRoutine(routineId);
      final match = routine.sessions.where((s) => s.id == sessionId).toList();
      if (match.isEmpty) return null;
      return workoutExercisesFromPlanSession(planSession: match.single);
    } catch (_) {
      return null;
    }
  }

  bool _isOfflineOrUnreachableError(Object error) {
    return error is DioException &&
        HttpErrorHandler.isConnectivityError(error);
  }

  // Adiciona um novo exercício à lista
  void addExercise(WorkoutExercise exercise) {
    final currentState = state;
    if (currentState is AsyncData<List<WorkoutExercise>>) {
      final currentExercises = currentState.value;
      state = AsyncValue.data([...currentExercises, exercise]);
    }
  }

  // Remove um exercício da lista
  void removeExercise(String exerciseId) {
    final currentState = state;
    if (currentState is AsyncData<List<WorkoutExercise>>) {
      final currentExercises = currentState.value;
      final filteredExercises = currentExercises
          .where((exercise) => exercise.id != exerciseId)
          .toList();
      state = AsyncValue.data(filteredExercises);
    }
  }

  // Limpa todos os exercícios apenas em memória (sem tocar template/backend).
  void clearExercises() {
    state = const AsyncValue.data(<WorkoutExercise>[]);
  }

  // Remove um exercício da sessão no backend
  Future<void> removeExerciseFromSession(
    String sessionId,
    String exerciseId,
  ) async {
    // Decide a ação baseada no contexto da tela (template / execution / editing)
    final mode = ref.read(workoutScreenModeProvider);
    final workoutSessionId = ref.read(workoutSessionIdProvider);

    // 1) Modo template: removemos do template da Session (API DELETE /session/:id/exercises/:exerciseId)
    if (mode == WorkoutScreenMode.template) {
      try {
        if (kDebugMode) {
          print(
            '🗑️ (template) Removendo exercício $exerciseId da sessão $sessionId',
          );
        }

        await _repository.removeExerciseFromSession(sessionId, exerciseId);
        // Remove da lista local após sucesso no backend
        removeExercise(exerciseId);

        if (kDebugMode) {
          print('✅ Exercício removido do template com sucesso');
        }
      } catch (e) {
        if (kDebugMode) {
          print('❌ Erro ao remover exercício (template): $e');
        }
        throw Exception('Erro ao remover exercício: $e');
      }
      return;
    }

    // 2) Modo editing: estamos editando um workout já registrado => persistir a alteração no workout (PATCH /workout/:id)
    if (mode == WorkoutScreenMode.editing) {
      try {
        if (kDebugMode) {
          print(
            '🗑️ (editing) Removendo exercício $exerciseId do treino registrado',
          );
        }

        // Atualiza estado local imediatamente para responsividade
        removeExercise(exerciseId);

        if (workoutSessionId == null) {
          throw Exception(
            'WorkoutSessionId não encontrado para editar treino.',
          );
        }

        // Constrói payload a partir do estado atual (após remoção)
        final currentState = state;
        final exercises = currentState is AsyncData<List<WorkoutExercise>>
            ? currentState.value
            : <WorkoutExercise>[];

        // Reutiliza o método existente para aplicar PATCH no workout
        await updateExistingWorkout(
          workoutSessionId: workoutSessionId,
          exercises: exercises,
        );

        if (kDebugMode) {
          print('✅ Exercício removido do workout registrado com sucesso');
        }
      } catch (e) {
        if (kDebugMode) {
          print('❌ Erro ao remover exercício (editing): $e');
        }
        throw Exception('Erro ao remover exercício: $e');
      }
      return;
    }

    // 3) Modo execution: removemos APENAS da sessão em memória (não altera o template do workout)
    if (mode == WorkoutScreenMode.execution) {
      if (kDebugMode) {
        print(
          '🗑️ (execution) Removendo exercício $exerciseId localmente (não altera template)',
        );
      }
      removeExercise(exerciseId);
      return;
    }

    // 4) Fallback: se não soubermos o modo, deduzimos pelo presence de workoutSessionId
    if (workoutSessionId != null) {
      // trata como edição de workout registrado
      try {
        if (kDebugMode) {
          print(
            '🗑️ (fallback->editing) Removendo exercício $exerciseId do treino registrado',
          );
        }
        removeExercise(exerciseId);
        final currentState = state;
        final exercises = currentState is AsyncData<List<WorkoutExercise>>
            ? currentState.value
            : <WorkoutExercise>[];
        await updateExistingWorkout(
          workoutSessionId: workoutSessionId,
          exercises: exercises,
        );
      } catch (e) {
        if (kDebugMode) {
          print('❌ Erro ao remover exercício (fallback): $e');
        }
        throw Exception('Erro ao remover exercício: $e');
      }
      return;
    }

    // 5) Se chegamos aqui, por segurança, tenta remover do template
    try {
      if (kDebugMode) {
        print(
          '🗑️ (fallback->template) Removendo exercício $exerciseId da sessão $sessionId',
        );
      }

      await _repository.removeExerciseFromSession(sessionId, exerciseId);
      removeExercise(exerciseId);
      if (kDebugMode) {
        print('✅ Exercício removido (fallback template)');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Erro ao remover exercício (fallback template): $e');
      }
      throw Exception('Erro ao remover exercício: $e');
    }
  }

  // Limpa o cache para permitir recarregamento
  void clearCache() {
    _isLoading = false;
    state = const AsyncValue.loading();
  }

  // Reordena exercícios
  void reorderExercises(int oldIndex, int newIndex) {
    final currentState = state;
    if (currentState is AsyncData<List<WorkoutExercise>>) {
      final exercises = List<WorkoutExercise>.from(currentState.value);
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final exercise = exercises.removeAt(oldIndex);
      exercises.insert(newIndex, exercise);
      state = AsyncValue.data(exercises);
      schedulePersistInProgressDraft();
    }
  }

  /// Substitui a lista inteira de exercícios por uma nova ordem.
  /// Usado para aplicar o resultado vindo do bottom-sheet de reordenação.
  void replaceExercises(
    List<WorkoutExercise> newExercises, {
    bool persistDraft = true,
  }) {
    if (newExercises.isEmpty) return;
    state = AsyncValue.data(List<WorkoutExercise>.from(newExercises));
    if (persistDraft) schedulePersistInProgressDraft();
  }

  // Salva os exercícios atualizados da sessão (apenas em modo template)
  Future<void> saveSessionExercises(String sessionId) async {
    final mode = ref.read(workoutScreenModeProvider);
    if (mode != WorkoutScreenMode.template) {
      throw Exception(
        'saveSessionExercises deve ser chamado apenas em modo template. '
        'Modo atual: $mode. '
        'Use updateExistingWorkout() para editar treinos passados.',
      );
    }

    final currentState = state;
    if (currentState is! AsyncData<List<WorkoutExercise>>) {
      throw Exception('Não há exercícios para salvar');
    }

    try {
      // TODO: Por enquanto, apenas simula salvamento
      // Quando o backend tiver endpoint específico para exercícios da sessão,
      // implementar a chamada real aqui

      if (kDebugMode) {
        print(
          '💾 Salvando ${currentState.value.length} exercícios da sessão $sessionId',
        );
      }

      // Constrói payload esperado pelo backend: { exercises: [{ exerciseId, order, config?, customName? }, ...] }
      final currentExercises = currentState.value;
      final Map<String, dynamic> payload = {
        'exercises': currentExercises.asMap().entries.map((entry) {
          final index = entry.key;
          final ex = entry.value;
          return {
            'exerciseId': ex.id,
            'order': index + 1,
            'customName': null,
            'config': ex.toConfigJson(),
          };
        }).toList(),
      };

      await _repository.patchSessionExercises(sessionId, payload);

      if (kDebugMode) {
        print('✅ Exercícios salvos com sucesso');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Erro ao salvar exercícios: $e');
      }
      throw Exception('Erro ao salvar exercícios: $e');
    }
  }

  // Força reload da sessão (útil para atualizações)
  Future<void> reloadSession(String sessionId, {String? routineId}) async {
    _isLoading = false; // Reset loading flag
    await loadSession(sessionId, routineId: routineId);
  }

  /// Carrega um treino já registrado pelo seu ID (modo edição).
  ///
  /// Chama GET /workout/:workoutId, converte a lista plana de SerieLog em
  /// [WorkoutExercise] via [WorkoutEditDto], e popula o
  /// estado para que a tela de treino exiba os dados pré-preenchidos.
  Future<void> loadExistingWorkout(String workoutId) async {
    if (_isLoading) return;
    _isLoading = true;
    state = const AsyncValue.loading();

    try {
      if (kDebugMode) {
        print('🔍 Carregando treino existente para edição: $workoutId');
      }

      final workoutData = await _repository.fetchWorkout(workoutId);
      final dto = WorkoutEditDto.fromJson(workoutData);

      if (kDebugMode) {
        print('📦 Workout data:');
        print('   id         : ${dto.id}');
        print('   startedAt  : ${dto.startedAt}');
        print('   endedAt    : ${dto.endedAt}');
        print('   isManual   : ${dto.isManual}');
        print('   routineId  : ${dto.routineId}');
        print('   routineName: ${dto.routineName}');
        print('   series cnt : ${dto.series.length}');
      }
      //TODO: imagino que isso poderia estar sendo feito na propria entity se não estiver errado diante de um clean architecture
      // Armazena o ID da WorkoutSession para referência durante edição
      ref.read(workoutSessionIdProvider.notifier).state = dto.id;
      if (kDebugMode) {
        print('📌 WorkoutSession ID armazenado: ${dto.id}');
      }

      // Calcula e armazena a duração original do treino
      if (dto.endedAt != null) {
        try {
          final originalDuration = dto.endedAt!.difference(dto.startedAt);
          ref.read(workoutOriginalDurationProvider.notifier).state =
              originalDuration;

          if (kDebugMode) {
            print(
              '⏱️ Duração original extraída: ${originalDuration.inMinutes} min',
            );
          }
        } catch (e) {
          if (kDebugMode) {
            print('⚠️ Falha ao calcular duração: $e');
          }
        }
      }

      final exercises =
          dto.toWorkoutExercises().map(TechniqueBlockMapper.normalize).toList();
      state = AsyncValue.data(exercises);

      if (kDebugMode) {
        print(
          '✅ Treino carregado para edição: ${exercises.length} exercícios',
        );
      }
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      if (kDebugMode) {
        print('❌ Erro ao carregar treino para edição: $e');
      }
    } finally {
      _isLoading = false;
    }
  }

  /// Inicia a execução de um treino criando uma WorkoutSession no backend.
  ///
  /// Deve ser chamado apenas em modo execution (após o usuário clicar em "Iniciar Treino").
  /// Cria a sessão com os exercícios carregados, armazenando o workoutSessionId
  /// para permitir recovery se o app crashear.
  ///
  /// Parâmetros:
  /// - routineId: ID da rotina associada (opcional)
  /// - sessionId: ID da sessão da rotina (opcional)
  /// - isManual: true se é um treino retroativo (manual date)
  Future<void> startExecution({
    String? routineId,
    String? sessionId,
    bool isManual = false,
  }) async {
    final mode = ref.read(workoutScreenModeProvider);
    if (mode != WorkoutScreenMode.execution) {
      throw Exception(
        'startExecution deve ser chamado apenas em modo execution. '
        'Modo atual: $mode',
      );
    }

        try {
      if (kDebugMode) {
        print('🚀 Iniciando execução de treino...');
      }

      final currentState = state;
      if (currentState is! AsyncData<List<WorkoutExercise>>) {
        throw Exception('Nenhum exercício carregado para iniciar execução');
      }

      final workoutLogService = ref.read(workoutLogServiceProvider);

      // Cria a WorkoutSession no backend com os exercícios e timestamp inicial
      final draftId = await ensureActiveDraftId(ref);

      final workoutSessionId = await workoutLogService.saveWorkout(
        exercises: currentState.value,
        routineId: routineId,
        startedAt: DateTime.now(),
        endedAt: DateTime.now(),
        isManual: isManual,
        sessionId: sessionId,
        draftId: draftId,
        gymId: await ref.read(trainingPlaceRepositoryProvider).gymIdForWorkout(),
      );

      ref.read(workoutSessionIdProvider.notifier).state = workoutSessionId;

      await flushPersistInProgressDraft();

      if (kDebugMode) {
        print('✅ WorkoutSession criada: $workoutSessionId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Erro ao iniciar execução: $e');
      }
      throw Exception('Erro ao iniciar execução de treino: $e');
    }
  }

  void updateExerciseExecution(
    String exerciseId,
    WorkoutExercise updatedExercise,
  ) {
    final mode = ref.read(workoutScreenModeProvider);
    if (mode != WorkoutScreenMode.execution) {
      throw Exception(
        'updateExerciseExecution deve ser chamado apenas em modo execution. '
        'Modo atual: $mode',
      );
    }
    _updateExerciseInMemory(exerciseId, updatedExercise);
  }

  // Atualiza um exercício durante edição de template/sessão
  void updateExerciseTemplate(
    String exerciseId,
    WorkoutExercise updatedExercise,
  ) {
    final mode = ref.read(workoutScreenModeProvider);
    if (mode != WorkoutScreenMode.template) {
      throw Exception(
        'updateExerciseTemplate deve ser chamado apenas em modo template. '
        'Modo atual: $mode',
      );
    }
    _updateExerciseInMemory(exerciseId, updatedExercise);
  }

  // Atualiza um exercício durante edição de treino passado (log)
  void updateExerciseLog(String exerciseId, WorkoutExercise updatedExercise) {
    final mode = ref.read(workoutScreenModeProvider);
    if (mode != WorkoutScreenMode.editing) {
      throw Exception(
        'updateExerciseLog deve ser chamado apenas em modo editing. '
        'Modo atual: $mode',
      );
    }
    _updateExerciseInMemory(exerciseId, updatedExercise);
  }

  // Método legado mantido para compatibilidade - depreciado em favor dos métodos específicos
  @Deprecated(
    'Use updateExerciseExecution, updateExerciseTemplate ou updateExerciseLog em vez disso. '
    'Este método será removido em versão futura.',
  )
  void updateExercise(String exerciseId, WorkoutExercise updatedExercise) {
    debugPrint(
      '[Provider.updateExercise] ⚠️ DEPRECATED: Use método específico (execution/template/log)',
    );
    _updateExerciseInMemory(exerciseId, updatedExercise);
  }

  // Helper privado: atualiza exercício em memória sem validação de modo
  void _updateExerciseInMemory(
    String exerciseId,
    WorkoutExercise updatedExercise,
  ) {
    _pendingExerciseUpdates[exerciseId] = updatedExercise;
    _memoryUpdateDebounce?.cancel();
    _memoryUpdateDebounce = Timer(
      const Duration(milliseconds: 350),
      flushPendingExerciseMemoryUpdates,
    );
  }

  /// Aplica imediatamente atualizações de série pendentes (ex.: antes de salvar).
  void flushPendingExerciseMemoryUpdates() {
    _memoryUpdateDebounce?.cancel();
    if (_pendingExerciseUpdates.isEmpty) return;

    final pending = Map<String, WorkoutExercise>.from(_pendingExerciseUpdates);
    _pendingExerciseUpdates.clear();
    for (final entry in pending.entries) {
      _applyExerciseMemoryUpdate(entry.key, entry.value);
    }
  }

  void _applyExerciseMemoryUpdate(
    String exerciseId,
    WorkoutExercise updatedExercise,
  ) {
    final normalized = TechniqueBlockMapper.normalize(updatedExercise);
    final currentState = state;
    if (currentState is! AsyncData<List<WorkoutExercise>>) return;

    final currentExercises = currentState.value;
    final existing = currentExercises
        .where((exercise) => exercise.id == exerciseId)
        .firstOrNull;
    if (existing != null && _exerciseDataEquals(existing, normalized)) return;

    final updatedExercises = currentExercises.map((exercise) {
      return exercise.id == exerciseId ? normalized : exercise;
    }).toList();
    state = AsyncValue.data(updatedExercises);
    schedulePersistInProgressDraft();
  }

  bool _exerciseDataEquals(WorkoutExercise a, WorkoutExercise b) {
    if (a.series != b.series ||
        a.reps != b.reps ||
        a.weight != b.weight ||
        a.rir != b.rir ||
        a.restTime != b.restTime ||
        a.notes != b.notes ||
        a.weightUnit != b.weightUnit) {
      return false;
    }
    if (a.entries.length != b.entries.length) return false;
    for (var i = 0; i < a.entries.length; i++) {
      final left = a.entries[i];
      final right = b.entries[i];
      if (left.weight != right.weight ||
          left.reps != right.reps ||
          left.done != right.done ||
          left.type != right.type ||
          left.isDerived != right.isDerived ||
          left.miniSetIndex != right.miniSetIndex) {
        return false;
      }
    }
    return true;
  }

  void setDraftExecutionContext(WorkoutDraftExecutionContext context) {
    _draftContext = context;
    if (_draftStartedAt == null && context.workoutStarted) {
      _draftStartedAt = DateTime.now();
    }
  }

  void schedulePersistInProgressDraft() {
    final ctx = _draftContext;
    if (ctx == null || !ctx.workoutStarted) return;

    _draftSaveDebounce?.cancel();
    _draftSaveDebounce = Timer(
      const Duration(milliseconds: 500),
      () => unawaited(flushPersistInProgressDraft()),
    );
  }

  Future<void> flushPersistInProgressDraft() async {
    flushPendingExerciseMemoryUpdates();

    final ctx = _draftContext;
    if (ctx == null || !ctx.workoutStarted) return;

    final currentState = state;
    if (currentState is! AsyncData<List<WorkoutExercise>>) return;

    final uid = ref.read(authStateProvider).user?.uid;
    if (uid == null || uid.isEmpty) return;

    final draftId = await ensureActiveDraftId(ref);
    final mapper = ref.read(workoutDraftSnapshotMapperProvider);
    final mode =
        ref.read(workoutScreenModeProvider) ?? WorkoutScreenMode.execution;
    final timerStartedAt = ref.read(workoutTimerProvider);

    final snapshot = mapper.fromExecutionState(
      exercises: currentState.value,
      screenMode: mode,
      workoutStarted: ctx.workoutStarted,
      subtitle: ctx.subtitle,
      workoutSessionId: ref.read(workoutSessionIdProvider),
      routineId: ctx.routineId,
      sessionId: ctx.sessionId,
      manualDate: ctx.manualDate,
      gymId: await ref.read(trainingPlaceRepositoryProvider).gymIdForWorkout(),
    );

    final draft = WorkoutDraft(
      id: draftId,
      userId: uid,
      status: WorkoutDraftStatus.inProgress,
      pendingOperation: PendingOperation.create,
      routineId: ctx.routineId,
      sessionId: ctx.sessionId,
      serverWorkoutId: ref.read(workoutSessionIdProvider),
      snapshotJson: mapper.encode(snapshot),
      startedAt: _draftStartedAt ?? DateTime.now(),
      manualDate: ctx.manualDate,
      timerStartedAt: timerStartedAt,
    );

    await ref.read(workoutDraftRepositoryProvider).saveInProgress(draft);
    // Home / Continuar treino precisam ver o rascunho na hora.
    ref.invalidate(activeWorkoutDraftProvider);
  }

  Future<String> ensureActiveDraftId(Ref ref) async {
    final existing = ref.read(activeDraftIdProvider);
    if (existing != null && existing.isNotEmpty) return existing;
    final id = WorkoutLocalIds.newDraftRowId();
    ref.read(activeDraftIdProvider.notifier).state = id;
    return id;
  }

  Future<void> loadDraftForResume(String draftId) async {
    final draft = await ref
        .read(workoutDraftRepositoryProvider)
        .getById(draftId);
    if (draft == null) {
      throw Exception('Rascunho não encontrado');
    }

    final mapper = ref.read(workoutDraftSnapshotMapperProvider);
    DraftSnapshotV1 snapshot;
    try {
      snapshot = mapper.decode(draft.snapshotJson);
    } catch (_) {
      throw WorkoutDraftCorruptException(draftId: draftId);
    }

    ref.read(activeDraftIdProvider.notifier).state = draft.id;
    _draftStartedAt = draft.startedAt;
    _draftContext = WorkoutDraftExecutionContext(
      workoutStarted: snapshot.workoutStarted,
      subtitle: snapshot.subtitle,
      routineId: snapshot.routineId ?? draft.routineId,
      sessionId: snapshot.sessionId ?? draft.sessionId,
      manualDate: draft.manualDate ??
          (snapshot.manualDateIso != null
              ? DateTime.tryParse(snapshot.manualDateIso!)
              : null),
    );

    applyDraftSnapshotToProviders(ref, snapshot);

    if (draft.timerStartedAt != null) {
      ref.read(workoutTimerProvider.notifier).restoreTimer(draft.timerStartedAt!);
    }
  }

  /// Atualiza um treino existente (editando log histórico).
  ///
  /// Deve ser chamado apenas em modo editing após o usuário editar um treino passado.
  /// Converte WorkoutExercise.entries para o formato esperado pelo backend e envia PATCH.
  ///
  /// Parâmetros:
  /// - workoutSessionId: ID da WorkoutSession a ser atualizada
  /// - exercises: lista de exercícios com modificações
  /// - endedAt: nova data/hora de término (opcional, se mudou a duração)
  Future<void> updateExistingWorkout({
    required String workoutSessionId,
    required List<WorkoutExercise> exercises,
    DateTime? endedAt,
  }) async {
    final mode = ref.read(workoutScreenModeProvider);
    if (mode != WorkoutScreenMode.editing) {
      throw Exception(
        'updateExistingWorkout deve ser chamado apenas em modo editing. '
        'Modo atual: $mode',
      );
    }

    try {
      if (kDebugMode) {
        print(
          '📝 Atualizando treino existente: $workoutSessionId com ${exercises.length} exercícios',
        );
      }

      final WorkoutLogService workoutLogService = ref.read(
        workoutLogServiceProvider,
      );

      // Constrói payload similiar a saveWorkout mas como PATCH
      final gymId = await ref
          .read(trainingPlaceRepositoryProvider)
          .gymIdForWorkout();
      final Map<String, dynamic> payload = {
        if (gymId != null) 'gymId': gymId,
        'exercises': exercises
            .asMap()
            .entries
            .map(
              (e) => workoutLogService.exerciseToWorkoutExerciseDto(
                e.value,
                order: e.key + 1,
              ),
            )
            .toList(),
      };

      if (endedAt != null) {
        payload['endedAt'] = endedAt.toIso8601String();
      }

      // Envia PATCH para atualizar a WorkoutSession
      await _repository.patchWorkout(workoutSessionId, payload);

      if (kDebugMode) {
        print('✅ Treino atualizado com sucesso');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Erro ao atualizar treino existente: $e');
      }
      throw Exception('Erro ao atualizar treino: $e');
    }
  }
}

void applyDraftSnapshotToProviders(Ref ref, DraftSnapshotV1 snapshot) {
  ref.read(workoutScreenModeProvider.notifier).state = WorkoutScreenMode.values
      .firstWhere(
        (m) => m.name == snapshot.screenMode,
        orElse: () => WorkoutScreenMode.execution,
      );
  ref
      .read(workoutDayExercisesProvider.notifier)
      .replaceExercises(snapshot.exercises, persistDraft: false);
  ref.read(workoutSessionIdProvider.notifier).state = snapshot.workoutSessionId;
  final gymId = snapshot.gymId;
  if (gymId != null && gymId.isNotEmpty) {
    ref.read(trainingPlaceRepositoryProvider).touchGym(gymId);
  }
}
