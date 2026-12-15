import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/config/app_config.dart';
import 'screens/add_visiteur_screen.dart';
import 'screens/home_screen.dart';
import 'screens/visites_confirmees_screen.dart';
import 'theme/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await AppConfig.load();
  } catch (e) {
    // .env absent ou incomplet : on l'affiche plutôt que de planter au premier appel.
    runApp(ConfigErrorApp(message: e.toString()));
    return;
  }
  runApp(const VisitorApp());
}

/// Écran affiché quand `.env` manque ou est incomplet.
class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: pacTheme(),
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(PacSpace.s6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.settings_outlined, size: 40, color: PacColors.dangerStrong),
                const SizedBox(height: PacSpace.s4),
                Text('Configuration incomplète',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: PacSpace.s2),
                Text(message),
                const SizedBox(height: PacSpace.s4),
                const Text(
                    'Copiez .env.example en .env, renseignez API_BASE_URL et '
                    'TERMINAL_API_KEY, puis relancez l\'application.'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class VisitorApp extends StatelessWidget {
  const VisitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: pacTheme(),
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  final GlobalKey<HomeScreenState> homeKey = GlobalKey<HomeScreenState>();
  final GlobalKey<VisitesConfirmeesScreenState> confirmeesKey =
      GlobalKey<VisitesConfirmeesScreenState>();

  static const _titres = ['PAC-CI · Visiteurs', 'Nouvelle visite', 'Visites terminées'];

  void ouvrirAccueil() {
    setState(() => selectedIndex = 0);
    homeKey.currentState?.chargerDonnees();
  }

  void _selectionner(int index) {
    setState(() => selectedIndex = index);
    if (index == 0) homeKey.currentState?.chargerDonnees();
    if (index == 2) confirmeesKey.currentState?.chargerDonnees();
  }

  @override
  Widget build(BuildContext context) {
    final isHome = selectedIndex == 0;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: PacSpace.s4,
        title: Row(children: [
          if (isHome) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(PacRadius.md),
              child: Image.asset('assets/logo/pac-ci-logo.png',
                  width: 32, height: 32, semanticLabel: 'Logo PAC-CI'),
            ),
            const SizedBox(width: PacSpace.s3),
          ],
          Flexible(child: Text(_titres[selectedIndex], overflow: TextOverflow.ellipsis)),
        ]),
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: [
          HomeScreen(key: homeKey),
          AddVisiteurScreen(onSaved: ouvrirAccueil),
          VisitesConfirmeesScreen(key: confirmeesKey),
        ],
      ),
      floatingActionButton: isHome
          ? FloatingActionButton(
              onPressed: () => _selectionner(1),
              tooltip: 'Nouvelle visite',
              child: const Icon(Icons.person_add_alt_1_outlined),
            )
          : null,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: PacColors.border)),
          boxShadow: PacShadow.raised,
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: _selectionner,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.badge_outlined),
              selectedIcon: Icon(Icons.badge),
              label: 'En cours',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_add_alt_1_outlined),
              selectedIcon: Icon(Icons.person_add_alt_1),
              label: 'Nouvelle',
            ),
            NavigationDestination(
              icon: Icon(Icons.fact_check_outlined),
              selectedIcon: Icon(Icons.fact_check),
              label: 'Terminées',
            ),
          ],
        ),
      ),
    );
  }
}
