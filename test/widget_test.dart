import 'package:flutter_test/flutter_test.dart';
import 'package:handwritten_notes_app/main.dart';
import 'package:handwritten_notes_app/services/app_state_service.dart';

void main() {
  testWidgets('Handwritten Notes app launches cleanly', (WidgetTester tester) async {
    final state = AppStateService();
    await tester.pumpWidget(HandwrittenNotesApp(appState: state));
    expect(find.textContaining('Handwritten'), findsOneWidget);
  });
}
