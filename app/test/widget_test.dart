import 'package:finquest/main.dart';
import 'package:finquest/state/game_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('FinQuest launches offline on Arena tab and opens Profil CloudSyncCard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(FinQuestApp(store: GameStore.preview()));
    await tester.pumpAndSettle();

    expect(find.text('Arena FinQuest'), findsOneWidget);
    expect(find.text('Arena Pertarungan'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    expect(find.text('Profil Pahlawan'), findsOneWidget);
    expect(find.text('Akun & Cadangan Cloud'), findsOneWidget);
    expect(find.text('Masuk / Daftar'), findsOneWidget);
  });
}
