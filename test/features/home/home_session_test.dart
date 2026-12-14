import 'package:flutter_test/flutter_test.dart';
import 'package:iron_log/features/home/domain/home_session.dart';

void main() {
  final sessions = [
    const HomeSessionSlot(id: 'lower', order: 1),
    const HomeSessionSlot(id: 'upper', order: 2),
  ];
  final monday = DateTime(2026, 12, 14);

  test('rascunho vence a próxima e a escolha', () {
    expect(
      resolveHomeSessionId(
        sessions: sessions,
        draftSessionId: 'upper',
        lastCompletedId: 'lower',
        manualSessionId: 'lower',
        manualDay: monday,
        today: monday,
      ),
      'upper',
    );
  });

  test('escolha do mesmo dia vence a próxima', () {
    expect(
      resolveHomeSessionId(
        sessions: sessions,
        lastCompletedId: 'lower',
        manualSessionId: 'lower',
        manualDay: monday,
        today: monday,
      ),
      'lower',
    );
  });

  test('outro dia descarta a escolha e segue o plano', () {
    expect(
      resolveHomeSessionId(
        sessions: sessions,
        lastCompletedId: 'lower',
        manualSessionId: 'lower',
        manualDay: DateTime(2026, 12, 13),
        today: monday,
      ),
      'upper',
    );
  });

  test('depois da última sessão volta à primeira', () {
    expect(
      resolveHomeSessionId(
        sessions: sessions,
        lastCompletedId: 'upper',
        today: DateTime(2026, 12, 16),
      ),
      'lower',
    );
  });

  test('dia da semana não escolhe a sessão', () {
    final wednesday = DateTime(2026, 12, 16);
    expect(wednesday.weekday, 3);
    expect(
      resolveHomeSessionId(sessions: sessions, today: wednesday),
      'lower',
    );
  });
}
