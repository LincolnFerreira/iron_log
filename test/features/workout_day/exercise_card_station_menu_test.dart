import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iron_log/features/training_place/domain/entities/exercise_station.dart';
import 'package:iron_log/features/training_place/domain/entities/gym.dart';
import 'package:iron_log/features/training_place/training_place_providers.dart';
import 'package:iron_log/features/workout_day/domain/entities/exercise_tag.dart';
import 'package:iron_log/features/workout_day/domain/entities/workout_exercise.dart';
import 'package:iron_log/features/workout_day/domain/enums/workout_screen_mode.dart';
import 'package:iron_log/features/workout_day/presentation/organisms/exercise_card.dart';
import 'package:iron_log/features/workout_day/presentation/providers/workout_day_provider.dart';

import '../training_place/fake_training_place_repository.dart';

Gym _gym(String id) => Gym(id: id, name: 'A', updatedAt: DateTime(2026));

WorkoutExercise _exercise({
  String? equipmentName = 'Máquina',
  String? stationId,
  String? stationNickname,
}) {
  return WorkoutExercise(
    id: 'ex1',
    name: 'Leg Press',
    tag: ExerciseTag.multi,
    muscles: 'Quadríceps',
    variation: 'Traditional',
    series: 3,
    reps: '10',
    weight: '40',
    rir: 2,
    restTime: 90,
    equipmentName: equipmentName,
    stationId: stationId,
    stationNickname: stationNickname,
  );
}

Future<Finder> _openMenu(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.more_vert));
  await tester.pumpAndSettle();
  return find.byType(PopupMenuItem<String>);
}

/// Host controlado: espelha o fluxo de produção, em que o pai reconstrói o
/// card com o exercício atualizado após o push no provider. Aqui, o card
/// notifica via `onExerciseUpdated` e o host re-renderiza.
class _CardHost extends StatefulWidget {
  const _CardHost({
    required this.initial,
    this.mode = WorkoutScreenMode.execution,
    this.sessionId,
    this.repo,
  });

  final WorkoutExercise initial;
  final WorkoutScreenMode mode;
  final String? sessionId;
  final FakeTrainingPlaceRepository? repo;

  @override
  State<_CardHost> createState() => _CardHostState();
}

class _CardHostState extends State<_CardHost> {
  late WorkoutExercise _current;

  @override
  void initState() {
    super.initState();
    _current = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        workoutScreenModeProvider.overrideWith((ref) => widget.mode),
        trainingPlaceRepositoryProvider.overrideWithValue(
          widget.repo ?? FakeTrainingPlaceRepository(),
        ),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ExerciseCard(
              exercise: _current,
              sessionId: widget.sessionId,
              onExerciseUpdated: (updated) =>
                  setState(() => _current = updated),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _wrap(
  WorkoutExercise exercise, {
  WorkoutScreenMode mode = WorkoutScreenMode.execution,
  String? sessionId,
  FakeTrainingPlaceRepository? repo,
}) {
  return _CardHost(
    initial: exercise,
    mode: mode,
    sessionId: sessionId,
    repo: repo,
  );
}

void main() {
  testWidgets(
    'gate ativo e sem estação: fileira sem CTA de máquina e menu tem "Escolher máquina"',
    (tester) async {
      await tester.pumpWidget(
        _wrap(_exercise(), sessionId: 's1'),
      );
      await tester.pumpAndSettle();

      // Nenhum chip de CTA de máquina na fileira.
      expect(find.text('Escolher máquina'), findsNothing);

      // Menu ⋮ contém o item de escolher máquina.
      await _openMenu(tester);
      expect(find.text('Escolher máquina'), findsOneWidget);
      expect(find.text('Editar'), findsOneWidget);
      expect(find.text('Remover'), findsOneWidget);
    },
  );

  testWidgets('gate falso (barra): menu sem item de máquina', (tester) async {
    await tester.pumpWidget(
      _wrap(_exercise(equipmentName: 'Barra'), sessionId: 's1'),
    );
    await tester.pumpAndSettle();

    await _openMenu(tester);
    expect(find.text('Escolher máquina'), findsNothing);
    expect(find.text('Alterar máquina'), findsNothing);
    expect(find.text('Remover máquina'), findsNothing);
  });

  testWidgets('modo template: menu sem item de máquina', (tester) async {
    await tester.pumpWidget(
      _wrap(
        _exercise(),
        mode: WorkoutScreenMode.template,
        sessionId: 's1',
      ),
    );
    await tester.pumpAndSettle();

    await _openMenu(tester);
    expect(find.text('Escolher máquina'), findsNothing);
  });

  testWidgets(
    'com estação selecionada: chip do nickname visível e menu mostra "Alterar máquina"',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          _exercise(stationId: 'st1', stationNickname: 'Leg press preta'),
          sessionId: 's1',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Leg press preta'), findsOneWidget);

      await _openMenu(tester);
      expect(find.text('Alterar máquina'), findsOneWidget);
      expect(find.text('Escolher máquina'), findsNothing);
    },
  );

  testWidgets(
    '"Remover máquina" no menu limpa apenas a estação, preservando o exercício',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          _exercise(stationId: 'st1', stationNickname: 'Leg press preta'),
          sessionId: 's1',
        ),
      );
      await tester.pumpAndSettle();

      await _openMenu(tester);
      expect(find.text('Remover máquina'), findsOneWidget);
      await tester.tap(find.text('Remover máquina'));
      await tester.pumpAndSettle();
      // Descarrega o debounce de atualização em memória do provider (350ms).
      await tester.pump(const Duration(milliseconds: 400));

      // Chip some e o exercício permanece no card.
      expect(find.text('Leg press preta'), findsNothing);
      expect(find.text('Leg Press'), findsOneWidget);

      // O menu volta a oferecer "Escolher máquina" (sem "Remover máquina").
      await _openMenu(tester);
      expect(find.text('Escolher máquina'), findsOneWidget);
      expect(find.text('Remover máquina'), findsNothing);
      expect(find.text('Editar'), findsOneWidget);
      expect(find.text('Remover'), findsOneWidget);
    },
  );

  testWidgets(
    'sem estação: menu NÃO mostra "Remover máquina"',
    (tester) async {
      await tester.pumpWidget(_wrap(_exercise(), sessionId: 's1'));
      await tester.pumpAndSettle();

      await _openMenu(tester);
      expect(find.text('Remover máquina'), findsNothing);
    },
  );

  testWidgets(
    'pré-seleção: única estação candidata é aplicada automaticamente (0 toques)',
    (tester) async {
      final repo = FakeTrainingPlaceRepository(
        gyms: [_gym('g1')],
        stations: [
          const ExerciseStation(
            id: 'st1',
            exerciseId: 'ex1',
            nickname: 'Leg press preta',
          ),
        ],
      );
      await tester.pumpWidget(_wrap(_exercise(), repo: repo));
      await tester.pumpAndSettle();
      // Descarrega o debounce de atualização em memória do provider (350ms).
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Leg press preta'), findsOneWidget);
      // Em momento algum um chip "Escolher máquina" é exibido.
      expect(find.text('Escolher máquina'), findsNothing);
    },
  );

  testWidgets(
    'pré-seleção: com múltiplas candidatas, a última usada (primeira do repo) é aplicada',
    (tester) async {
      final repo = FakeTrainingPlaceRepository(
        gyms: [_gym('g1')],
        stations: [
          const ExerciseStation(
            id: 'st1',
            exerciseId: 'ex1',
            nickname: 'Leg press preta',
          ),
          const ExerciseStation(
            id: 'st2',
            exerciseId: 'ex1',
            nickname: 'Leg press branca',
          ),
        ],
      );
      await tester.pumpWidget(_wrap(_exercise(), repo: repo));
      await tester.pumpAndSettle();
      // Descarrega o debounce de atualização em memória do provider (350ms).
      await tester.pump(const Duration(milliseconds: 400));

      // A primeira da ordenação (mais recentemente usada) é pré-selecionada.
      expect(find.text('Leg press preta'), findsOneWidget);
      expect(find.text('Leg press branca'), findsNothing);
    },
  );

  testWidgets(
    'pré-seleção: sem candidatas, nenhuma aplicação e sem chip vazio',
    (tester) async {
      await tester.pumpWidget(
        _wrap(_exercise(), repo: FakeTrainingPlaceRepository(gyms: [_gym('g1')])),
      );
      await tester.pumpAndSettle();
      // Descarrega o debounce de atualização em memória do provider (350ms).
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Escolher máquina'), findsNothing);
    },
  );
}
