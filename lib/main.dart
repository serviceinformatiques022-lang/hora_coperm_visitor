import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/add_visiteur_screen.dart';
import 'screens/visites_confirmees_screen.dart';

void main() {
  runApp(const VisitorApp());
}

class VisitorApp extends StatelessWidget {
  const VisitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // title: 'Visitor',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F8FF),
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF214FE5)),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF6F8FF),
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
      ),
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

  void ouvrirAccueil() {
    setState(() => selectedIndex = 0);
    homeKey.currentState?.chargerDonnees();
  }

  @override
  Widget build(BuildContext context) {
    final isHome = selectedIndex == 0;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(20),
        child: AppBar(
          automaticallyImplyLeading: false,
        ),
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
              onPressed: () => setState(() => selectedIndex = 1),
              backgroundColor: const Color(0xFF003CB8),
              foregroundColor: Colors.white,
              elevation: 5,
              shape: const CircleBorder(),
              child: const Icon(Icons.add, size: 29),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFEFF1F7))),
        ),
        child: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: (index) {
            setState(() => selectedIndex = index);
            if (index == 0) homeKey.currentState?.chargerDonnees();
            if (index == 2) confirmeesKey.currentState?.chargerDonnees();
          },
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: const Color(0xFF0645D8),
          unselectedItemColor: const Color(0xFF444B5D),
          selectedFontSize: 11,
          unselectedFontSize: 11,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long),
              label: "Visite en cours",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_add_alt_1_outlined),
              activeIcon: Icon(Icons.person_add_alt_1),
              label: "Nouvelle visite",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.fact_check_outlined),
              activeIcon: Icon(Icons.fact_check),
              label: "Visites confirmées",
            ),
          ],
        ),
      ),
    );
  }
}