import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:visitor/core/network/api_client.dart';
import 'package:visitor/main.dart';
import 'package:visitor/models/visiteur.dart';
import 'package:visitor/screens/add_visiteur_screen.dart';
import 'package:visitor/screens/home_screen.dart';
import 'package:visitor/services/api_service.dart';
import 'package:visitor/theme/theme.dart';

/// Faux serveur : deux visiteurs connus. `by-cni` cherche le numéro exact,
/// `search-cni` le début du numéro (3 caractères minimum), comme l'API.
const connus = [
  {'nom': 'Stan', 'prenom': 'Zeze', 'num_cni': 'CI08766456', 'telephone': '0747064447'},
  {'nom': 'Kone', 'prenom': 'Awa', 'num_cni': 'CI0877123', 'telephone': '0102030405'},
];

http.Client fauxServeur() => MockClient((req) async {
      final path = req.url.path;
      if (path.endsWith('/visiteur/by-cni/')) {
        final cni = req.url.queryParameters['num_cni']!.toUpperCase();
        final v = connus.where((c) => c['num_cni'] == cni).firstOrNull;
        return http.Response(
            jsonEncode({'success': true, 'found': v != null, 'visiteur': v}), 200);
      }
      if (path.endsWith('/visiteur/search-cni/')) {
        final q = req.url.queryParameters['q']!.toUpperCase();
        final r = q.length < 3
            ? const []
            : connus.where((c) => c['num_cni']!.startsWith(q)).toList();
        return http.Response(
            jsonEncode({'success': true, 'count': r.length, 'results': r}), 200);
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

  testWidgets('Le début du numéro propose les visiteurs déjà venus', (tester) async {
    await ouvrirFormulaire(tester);

    await tester.enterText(champ('Numéro de la pièce'), 'ci087');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('CI08766456'), findsOneWidget);
    expect(find.text('CI0877123'), findsOneWidget);
    expect(texte(tester, 'Nom'), isEmpty);

    await tester.tap(find.text('CI0877123'));
    await tester.pumpAndSettle();

    expect(texte(tester, 'Numéro de la pièce'), 'CI0877123');
    expect(texte(tester, 'Nom'), 'Kone');
    expect(texte(tester, 'Prénom'), 'Awa');
    expect(find.text('CI08766456'), findsNothing);
  });

  testWidgets('Le départ demande de restituer les documents avant confirmation',
      (tester) async {
    var departsEnvoyes = 0;
    ApiService.client = ApiClient(
      baseUrl: 'http://test/api',
      terminalKey: 'cle-test',
      client: MockClient((req) async {
        final path = req.url.path;
        if (path.endsWith('/visiteur/actifs/')) {
          return http.Response(
              jsonEncode({
                'results': [
                  {'id': 7, 'nom': 'Stan', 'prenom': 'Zeze', 'num_cni': 'CI08766456',
                   'telephone': '0747064447', 'heure_arr': '08:00', 'motif': 'RDV',
                   'date': '2026-12-15'}
                ]
              }),
              200);
        }
        if (path.endsWith('/visiteur/7/confirm-depart/')) {
          departsEnvoyes++;
          return http.Response(jsonEncode({'success': true, 'heure_dep': '10:00'}), 200);
        }
        if (path.endsWith('/visiteur/statistiques/')) {
          return http.Response(jsonEncode({}), 200);
        }
        return http.Response(jsonEncode({'results': []}), 200);
      }),
    );
    await tester.pumpWidget(MaterialApp(
        theme: pacTheme(), home: const Scaffold(body: HomeScreen())));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirmer le départ'));
    await tester.pumpAndSettle();
    expect(find.textContaining('restitué au visiteur tous les documents'),
        findsOneWidget);

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(departsEnvoyes, 0);

    await tester.tap(find.text('Confirmer le départ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Documents restitués, confirmer'));
    await tester.pumpAndSettle();
    expect(departsEnvoyes, 1);
  });

  test('Une visite en cours dépasse la durée maximale à 8 h', () {
    final v = Visiteur.fromJson({
      'id': 1, 'nom': 'Stan', 'prenom': 'Zeze', 'num_cni': 'CI1',
      'heure_arr': '08:30:00', 'heure_dep': null, 'date': '2026-12-15', 'motif': 'RDV',
    });
    expect(v.depasseDureeMax(DateTime(2026, 12, 15, 16, 29)), isFalse);
    expect(v.depasseDureeMax(DateTime(2026, 12, 15, 16, 30)), isTrue);
    expect(v.depasseDureeMax(DateTime(2026, 12, 16, 9, 0)), isTrue);

    final partie = Visiteur.fromJson({
      'id': 2, 'nom': 'Kone', 'prenom': 'Awa', 'num_cni': 'CI2', 'heure_arr': '08:00:00',
      'heure_dep': '16:00:00', 'date': '2026-12-15', 'motif': 'RDV', 'depart_auto': true,
    });
    expect(partie.depasseDureeMax(DateTime(2026, 12, 15, 20, 0)), isFalse);
    expect(partie.departAuto, isTrue);
  });
}
