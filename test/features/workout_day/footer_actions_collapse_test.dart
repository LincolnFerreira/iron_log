import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iron_log/features/workout_day/domain/entities/exercise_tag.dart';
import 'package:iron_log/features/workout_day/domain/entities/workout_exercise.dart';
import 'package:iron_log/features/workout_day/domain/enums/workout_screen_mode.dart';
import 'package:iron_log/features/workout_day/presentation/organisms/footer_actions.dart';
import 'package:iron_log/features/workout_day/presentation/providers/workout_day_provider.dart';
import 'package:iron_log/features/workout_day/presentation/workout_test_keys.dart';

WorkoutExercise _exercise(String id, {int series = 3}) {
  return WorkoutExercise(
    id: id,
    name: 'Leg Press $id',
    tag: ExerciseTag.multi,
    muscles: 'Quadríceps',
    variation: 'Traditional',
    series: series,
    reps: '10',
    weight: '40',
    rir: 2,
    restTime: 90,
    equipmentName: 'Máquina',
  );
}

/// Harness mínimo: FooterActions renderizado em um Scaffold (não em
/// bottomNavigationBar) — a API e o comportamento são os mesmos.
Widget _wrap(
  List<WorkoutExercise> exercises, {
  bool workoutStarted = false,
  bool isManual = false,
  bool isLoading = false,
  void Function()? onStartWorkout,
  void Function()? onFinishWorkout,
  void Function()? onDiscard,
  void Function()? onSaveTrain,
}) {
  return ProviderScope(
    overrides: [
      workoutScreenModeProvider.overrideWith(
        (ref) => WorkoutScreenMode.execution,
      ),
    ],
    child: MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: FooterActions(
            exercises: exercises,
            sessionTitle: 'Push A',
            workoutStarted: workoutStarted,
            isManual: isManual,
            isLoading: isLoading,
            onStartWorkout: onStartWorkout,
            onFinishWorkout: onFinishWorkout,
            onDiscard: onDiscard,
            onSaveTrain: onSaveTrain,
          ),
        ),
      ),
    ),
  );
}

Future<void> _dragHandle(WidgetTester tester, double dy) async {
  await tester.drag(find.byKey(WorkoutTestKeys.footerHandle), Offset(0, dy));
  // Pumps fixos: completa a animação (260ms) sem depender de timers de rede
  // que fariam pumpAndSettle estourar timeout.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

/// Pump fixo equivalente ao settle — evita timeout com timers de HTTP
/// disparados pelos providers de sugestão/histórico.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('nível inicial é standard (sem painel peek)', (tester) async {
    await tester.pumpWidget(_wrap([_exercise('ex1')]));
    await _settle(tester);

    expect(find.byKey(WorkoutTestKeys.footerPeek), findsNothing);
    expect(find.byKey(WorkoutTestKeys.footerHandle), findsOneWidget);
  });

  testWidgets(
    'drag para baixo entra em peek: assistente oculto e CTAs visíveis',
    (tester) async {
      await tester.pumpWidget(
        _wrap([_exercise('ex1')], workoutStarted: true),
      );
      await _settle(tester);
      // Assistente aberto (workoutStarted): chips visíveis no padrão.
      expect(find.text('-2.5'), findsOneWidget);

      await _dragHandle(tester, 80);
      await _settle(tester);

      // Painel em peek: linha compacta presente; assistente oculto; CTA ok.
      expect(find.byKey(WorkoutTestKeys.footerPeek), findsOneWidget);
      expect(find.text('-2.5'), findsNothing);
      expect(find.text('+2.5'), findsNothing);
      expect(find.text('Finalizar Treino'), findsOneWidget);
    },
  );

  testWidgets('drag para cima volta ao padrão com assistente', (tester) async {
    await tester.pumpWidget(
      _wrap([_exercise('ex1')], workoutStarted: true),
    );
    await _settle(tester);
    await _dragHandle(tester, 80);
    expect(find.byKey(WorkoutTestKeys.footerPeek), findsOneWidget);

    await _dragHandle(tester, -80);
    await _settle(tester);

    expect(find.byKey(WorkoutTestKeys.footerPeek), findsNothing);
    expect(find.text('-2.5'), findsOneWidget);
  });

  testWidgets('tap no handle em peek volta ao padrão', (tester) async {
    await tester.pumpWidget(
      _wrap([_exercise('ex1')], workoutStarted: true),
    );
    await _settle(tester);
    await _dragHandle(tester, 80);
    expect(find.byKey(WorkoutTestKeys.footerPeek), findsOneWidget);

    await tester.tap(find.byKey(WorkoutTestKeys.footerHandle));
    await _settle(tester);

    expect(find.byKey(WorkoutTestKeys.footerPeek), findsNothing);
  });

  testWidgets('drag parcial (abaixo do limiar) não muda o nível', (tester) async {
    await tester.pumpWidget(
      _wrap([_exercise('ex1')], workoutStarted: true),
    );
    await _settle(tester);

    await _dragHandle(tester, 24);
    await _settle(tester);

    expect(find.byKey(WorkoutTestKeys.footerPeek), findsNothing);
    expect(find.text('-2.5'), findsOneWidget);
  });

  testWidgets('expand em peek volta ao padrão e restaura assistente',
      (tester) async {
    await tester.pumpWidget(
      _wrap([_exercise('ex1')], workoutStarted: true),
    );
    await _settle(tester);
    await _dragHandle(tester, 80);
    expect(find.byKey(WorkoutTestKeys.footerPeek), findsOneWidget);

    // Ícone do botão expand (mesmo botão existente) em peek.
    await tester.tap(find.byIcon(Icons.expand_less));
    await _settle(tester);

    expect(find.byKey(WorkoutTestKeys.footerPeek), findsNothing);
    // Assistente restaurado no estado que estava (aberto).
    expect(find.text('-2.5'), findsOneWidget);
  });

  testWidgets('expand no padrão recolhe assistente como hoje', (tester) async {
    await tester.pumpWidget(
      _wrap([_exercise('ex1')], workoutStarted: true),
    );
    await _settle(tester);
    expect(find.text('-2.5'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.expand_less));
    await _settle(tester);
    expect(find.text('-2.5'), findsNothing);
    // Sem painel peek — o toggle do assistente não colapsa o rodapé.
    expect(find.byKey(WorkoutTestKeys.footerPeek), findsNothing);

    await tester.tap(find.byIcon(Icons.expand_more));
    await _settle(tester);
    expect(find.text('-2.5'), findsOneWidget);
  });

  testWidgets('em peek, "Iniciar treino" dispara o callback normalmente',
      (tester) async {
    var started = false;
    await tester.pumpWidget(
      _wrap(
        [_exercise('ex1')],
        onStartWorkout: () => started = true,
      ),
    );
    await _settle(tester);
    await _dragHandle(tester, 80);
    expect(find.byKey(WorkoutTestKeys.footerPeek), findsOneWidget);

    await tester.tap(find.byKey(WorkoutTestKeys.startWorkout));
    await _settle(tester);

    expect(started, isTrue);
  });

  testWidgets('loading desabilita CTAs em peek', (tester) async {
    var finished = false;
    await tester.pumpWidget(
      _wrap(
        [_exercise('ex1')],
        workoutStarted: true,
        isLoading: true,
        onFinishWorkout: () => finished = true,
      ),
    );
    await _settle(tester);
    await _dragHandle(tester, 80);
    expect(find.byKey(WorkoutTestKeys.footerPeek), findsOneWidget);

    await tester.tap(find.byKey(WorkoutTestKeys.finishWorkout));
    await _settle(tester);

    expect(finished, isFalse);
  });

  testWidgets(
    'workoutStarted false→true restaura standard e abre assistente (FR-07)',
    (tester) async {
      WorkoutExercise noneExercise = _exercise('ex1');
      Widget host = _wrap([noneExercise], onStartWorkout: () {});
      await tester.pumpWidget(host);
      await _settle(tester);
      await _dragHandle(tester, 80);
      expect(find.byKey(WorkoutTestKeys.footerPeek), findsOneWidget);

      // Simula a tela trocando workoutStarted (como _handleStartWorkout).
      await tester.pumpWidget(
        _wrap([noneExercise], workoutStarted: true),
      );
      await _settle(tester);

      expect(find.byKey(WorkoutTestKeys.footerPeek), findsNothing);
      expect(find.text('-2.5'), findsOneWidget);
    },
  );

  // ─── Remediação da análise (C1/C2 — edge cases da spec) ──────────────

  testWidgets('C1: troca de exercício focado em peek preserva o nível',
      (tester) async {
    await tester.pumpWidget(
      _wrap([_exercise('ex1'), _exercise('ex2')], workoutStarted: true),
    );
    await _settle(tester);
    await _dragHandle(tester, 80);
    expect(find.byKey(WorkoutTestKeys.footerPeek), findsOneWidget);

    // Avanço de série/foco muda o exercício focado (fluxo existente).
    final container = ProviderScope.containerOf(
      tester.element(find.byType(FooterActions)),
    );
    container.read(workoutFooterFocusProvider.notifier).state =
        const WorkoutFooterFocus(exerciseId: 'ex2', seriesIndex: 0);
    await _settle(tester);

    // Nível preservado: segue em peek, assistente oculto, CTA acessível.
    expect(find.byKey(WorkoutTestKeys.footerPeek), findsOneWidget);
    expect(find.text('-2.5'), findsNothing);
    expect(find.text('Finalizar Treino'), findsOneWidget);
  });

  testWidgets('C2: rodapé sem exercícios — peek não se aplica', (tester) async {
    await tester.pumpWidget(_wrap(const []));
    await _settle(tester);
    expect(find.byKey(WorkoutTestKeys.footerPeek), findsNothing);

    await _dragHandle(tester, 80);
    await _settle(tester);

    expect(find.byKey(WorkoutTestKeys.footerPeek), findsNothing);
  });
}
