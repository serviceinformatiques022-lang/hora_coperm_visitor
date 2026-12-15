import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:visitor/core/network/api_client.dart';
import 'package:visitor/main.dart';
import 'package:visitor/screens/add_visiteur_screen.dart';
import 'package:visitor/services/api_service.dart';
import 'package:visitor/theme/theme.dart';

/// Faux serveur : seul CI08766456 est connu (correspondance exacte, comme l'API).
http.Client fauxServeur() => MockClient((req) async {
      if (req.url.path.endsWith('/visiteur/by-cni/')) {
        final cni = req.url.queryParameters['num_cni']!.toUpperCase();
        final body = cni == 'CI08766456'
            ? {
                'success': true,
                'found': true,
                'visiteur': {
                  'nom': 'Stan',
                  'prenom': 'Zeze',
                  'num_cni': 'CI08766456',
                  'telephone': '0747064447',
                },
              }
            : {'success': true, 'found': false};
        return http.Response(jsonEncode(body), 200);
      }
      return http.Response(jsonEncode({'results': []}), 200);
    });

Future<void> ouvrirFormulaire(WidgetTester tester) async {
  await tester.pumpWidget(MaterialApp(
    theme: pacTheme(),
    home: Scaffold(body: AddVisiteurScreen(onSaved: () {})),
  ));
}

Finder champ(String label) => find.descendant(
      of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first,
      matching: find.byType(TextField),
    );

String texte(WidgetTester tester, String label) =>
    tester.widget<TextField>(champ(label)).controller!.text;

void main() {
  setUp(() {
    dotenv.loadFromString(envString: '''
API_BASE_URL=http://test/api
TERMINAL_API_KEY=cle-test
''');
    ApiService.client = ApiClient(
        baseUrl: 'http://test/api', terminalKey: 'cle-test', client: fauxServeur());
  });

  testWidgets("L'application affiche la navigation principale", (tester) async {
    await tester.pumpWidget(const VisitorApp());

    expect(find.text('En cours'), findsOneWidget);
    expect(find.text('Nouvelle'), findsOneWidget);
    expect(find.text('Terminées'), findsOneWidget);
  });

  testWidgets('Un numéro de pièce connu remplit nom, prénom et téléphone',
      (tester) async {
    await ouvrirFormulaire(tester);

    await tester.enterText(champ('Numéro de la pièce'), 'CI08766456');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(texte(tester, 'Nom'), 'Stan');
    expect(texte(tester, 'Prénom'), 'Zeze');
    expect(texte(tester, 'Numéro de téléphone'), '0747064447');
    expect(find.textContaining('Visiteur déjà venu'), findsOneWidget);
  });

  testWidgets("Un numéro inconnu n'efface pas une saisie faite à la main",
      (tester) async {
    await ouvrirFormulaire(tester);

    await tester.enterText(champ('Nom'), 'Kouassi');
    await tester.enterText(champ('Numéro de la pièce'), 'CI0000001');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(texte(tester, 'Nom'), 'Kouassi');
    expect(find.textContaining('Aucun visiteur avec ce numéro'), findsOneWidget);
  });

  testWidgets('Changer le numéro après un remplissage automatique vide les champs',
      (tester) async {
    await ouvrirFormulaire(tester);

    await tester.enterText(champ('Numéro de la pièce'), 'CI08766456');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await tester.enterText(champ('Numéro de la pièce'), 'CI0876645');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(texte(tester, 'Nom'), isEmpty);
  });
}
