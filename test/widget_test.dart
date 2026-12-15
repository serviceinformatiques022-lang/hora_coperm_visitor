import 'package:flutter_test/flutter_test.dart';

import 'package:visitor/main.dart';

void main() {
  testWidgets('L\'application affiche la navigation principale',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitorApp());

    expect(find.text('Visite en cours'), findsOneWidget);
    expect(find.text('Nouvelle visite'), findsWidgets);
    expect(find.text('Visites confirmées'), findsWidgets);
  });
}
