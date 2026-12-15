import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iron_log/features/exercise_evolution/domain/load_guidance.dart';
import 'package:iron_log/features/exercise_evolution/presentation/widgets/load_guidance_card.dart';
import 'package:iron_log/features/exercise_evolution/presentation/widgets/load_guidance_chip.dart';

LoadGuidance _guidance({
  required LoadGuidanceKind kind,
  LoadRuleSource rule = LoadRuleSource.automatic,
  int sessions = 4,
  double? load = 40,
}) {
  return LoadGuidance(
    kind: kind,
    ruleSource: rule,
    sessionsConsidered: sessions,
    referenceLoad: load,
    weightUnit: 'kg',
  );
}

Widget _host(Widget child) {
  return MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('LoadGuidanceChip', () {
    testWidgets('mostra "Subir carga" quando sugere subir', (tester) async {
      await tester.pumpWidget(
        _host(LoadGuidanceChip(guidance: _guidance(kind: LoadGuidanceKind.raise))),
      );
      await tester.pumpAndSettle();
      expect(find.text('Subir carga'), findsOneWidget);
    });

    testWidgets('mostra "Manter carga" quando sugere manter', (tester) async {
      await tester.pumpWidget(
        _host(LoadGuidanceChip(guidance: _guidance(kind: LoadGuidanceKind.hold))),
      );
      expect(find.text('Manter carga'), findsOneWidget);
    });

    testWidgets('não aparece sem sugestão (none)', (tester) async {
      await tester.pumpWidget(
        _host(LoadGuidanceChip(guidance: _guidance(kind: LoadGuidanceKind.none, sessions: 1, load: null))),
      );
      expect(find.text('Subir carga'), findsNothing);
      expect(find.text('Manter carga'), findsNothing);
    });
  });

  group('LoadGuidanceCard', () {
    testWidgets('mostra motivo com número de treinos e regra automática', (tester) async {
      await tester.pumpWidget(
        _host(LoadGuidanceCard(guidance: _guidance(kind: LoadGuidanceKind.raise))),
      );
      expect(find.text('Considerando os últimos 4 treinos.'), findsOneWidget);
      expect(find.text('Regra automática'), findsOneWidget);
      expect(find.textContaining('40 kg'), findsOneWidget);
    });

    testWidgets('mostra regra personalizada quando ativa', (tester) async {
      await tester.pumpWidget(
        _host(
          LoadGuidanceCard(
            guidance: _guidance(
              kind: LoadGuidanceKind.hold,
              rule: LoadRuleSource.custom,
            ),
          ),
        ),
      );
      expect(find.text('Regra personalizada'), findsOneWidget);
    });

    testWidgets('mostra frase de histórico insuficiente', (tester) async {
      await tester.pumpWidget(
        _host(
          LoadGuidanceCard(
            guidance: _guidance(kind: LoadGuidanceKind.none, sessions: 1, load: null),
          ),
        ),
      );
      expect(
        find.text('Ainda não há treinos suficientes para sugerir carga (mínimo 2).'),
        findsOneWidget,
      );
    });
  });
}
