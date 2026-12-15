import 'package:flutter_test/flutter_test.dart';

import 'package:visitor/main.dart';

void main() {
  testWidgets('L\'application affiche la navigation principale',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VisitorApp());

    expect(find.text('En cours'), findsOneWidget);
    expect(find.text('Nouvelle'), findsOneWidget);
    expect(find.text('Terminées'), findsOneWidget);
  });
}
