import 'package:flutter_test/flutter_test.dart';
import 'package:linguaverse/main.dart';

void main() {
  testWidgets('LinguaVerse shows splash branding', (tester) async {
    await tester.pumpWidget(const App());
    expect(find.text('LinguaVerse'), findsOneWidget);
  });
}
