import 'package:flutter/material.dart';
import '../models/visiteur.dart';
import '../services/api_service.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();

  List<Visiteur> visiteurs = [];
  List<Visiteur> visitesConfirmees = [];
  Map<String, dynamic> stats = {};

  bool loading = true;
  String search = '';
  int? confirmingId;

  static const int maxVisitesConfirmees = 5;

  @override
  void initState() {
    super.initState();
    chargerDonnees();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> chargerDonnees({String? successMessage}) async {
    if (mounted) setState(() => loading = true);

    try {
      final results = await Future.wait([
        ApiService.visiteursActifs(),
        ApiService.statistiques(),
        ApiService.visiteursConfirmes(),
      ]);

      if (!mounted) return;

      final toutesConfirmees = (results[2] as List)
          .map((e) => Visiteur.fromJson(e))
          .toList();

      final confirmeesDuJour = toutesConfirmees
          .where((v) => _estAujourdhui(v.date))
          .toList();

      confirmeesDuJour.sort((a, b) {
        final da = _parseDateHeure(a.date, a.heureDep);
        final db = _parseDateHeure(b.date, b.heureDep);
        return db.compareTo(da);
      });

      setState(() {
        visiteurs = (results[0] as List)
            .map((e) => Visiteur.fromJson(e))
            .toList();
        stats = results[1] as Map<String, dynamic>;

        visitesConfirmees = confirmeesDuJour
            .take(maxVisitesConfirmees)
            .toList();

        loading = false;
      });

      if (successMessage != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(successMessage),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur de chargement : $e"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  bool _estAujourdhui(String dateStr) {
    if (dateStr.trim().isEmpty) return false;
    final now = DateTime.now();

    try {
      final d = DateTime.parse(dateStr.trim());
      return d.year == now.year && d.month == now.month && d.day == now.day;
    } catch (_) {
      final parts = dateStr.trim().split('/');
      if (parts.length == 3) {
        final day = int.tryParse(parts[0]);
        final month = int.tryParse(parts[1]);
        final year = int.tryParse(parts[2]);
        if (day != null && month != null && year != null) {
          return day == now.day && month == now.month && year == now.year;
        }
      }

      final parts2 = dateStr.trim().split('-');
      if (parts2.length == 3) {
        final day = int.tryParse(parts2[0]);
        final month = int.tryParse(parts2[1]);
        final year = int.tryParse(parts2[2]);
        if (day != null && month != null && year != null) {
          return day == now.day && month == now.month && year == now.year;
        }
      }

      return false;
    }
  }

  DateTime _parseDateHeure(String date, String? heure) {
    try {
      final d = DateTime.parse(date.trim());
      if (heure != null && heure.trim().isNotEmpty) {
        final parts = heure.trim().split(':');
        if (parts.length >= 2) {
          final h = int.tryParse(parts[0]) ?? 0;
          final m = int.tryParse(parts[1]) ?? 0;
          return DateTime(d.year, d.month, d.day, h, m);
        }
      }
      return d;
    } catch (_) {
      return DateTime(1970);
    }
  }

  List<Visiteur> get visiteursFiltres {
    if (search.trim().isEmpty) return visiteurs;
    return visiteurs.where((v) {
      final nom = "${v.nom} ${v.prenom}".toLowerCase();
      return nom.contains(search.toLowerCase()) ||
          v.cni.toLowerCase().contains(search.toLowerCase());
    }).toList();
  }

  List<Visiteur> get visiteursFiltress {
    if (search.trim().isEmpty) return visitesConfirmees;
    final query = search.toLowerCase();
    return visitesConfirmees.where((v) {
      final nom = "${v.nom} ${v.prenom}".toLowerCase();
      return nom.contains(query) || v.cni.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> confirmerDepart(Visiteur visiteur) async {
    if (confirmingId != null) return;
    setState(() => confirmingId = visiteur.id);

    try {
      final result = await ApiService.confirmerDepart(visiteur.id);

      if (!mounted) return;

      final heure = result["heure_dep"] ?? "--:--";
      final message =
          "Départ de ${visiteur.nom} ${visiteur.prenom} confirmé à $heure.";

      setState(() => confirmingId = null);

      await chargerDonnees(successMessage: message);
    } catch (e) {
      if (!mounted) return;
      setState(() => confirmingId = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Impossible de confirmer le départ : $e"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget statistique({required String valeur, bool bleu = false}) {
    return Expanded(
      child: Container(
        height: 110,
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: bleu ? const Color(0xFF214FE5) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // const Spacer(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  valeur,
                  style: TextStyle(
                    color: bleu ? Colors.white : const Color(0xFF10243F),
                    fontSize: 29,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 5),
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text(
                    "visite(s)",
                    style: TextStyle(
                      color: bleu ? Colors.white : Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              bleu ? "En cours dans les locaux" : "Enregistrées aujourd'hui",
              style: TextStyle(
                color: bleu ? Colors.white70 : Colors.black54,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget carteVisiteur(Visiteur v) {
    final isConfirming = confirmingId == v.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFDCE8FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  "${v.prenom.isNotEmpty ? v.nom[0] : ""}${v.nom.isNotEmpty ? v.prenom[0] : ""}"
                      .toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFF0645D8),
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${v.nom} ${v.prenom}",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF10243F),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.groups_outlined,
                          size: 14,
                          color: Color(0xFF4B5670),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "${v.nbrVisiteur} personne${v.nbrVisiteur > 1 ? "s" : ""}",
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF4B5670),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFD1F3EF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.circle, color: Color(0xFF00675F), size: 9),
                    SizedBox(width: 5),
                    Text(
                      "En cours",
                      style: TextStyle(color: Color(0xFF00675F), fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 16,
                      color: Color(0xFF0645D8),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      "Arrivée : ${v.heureArr ?? "--:--"}",
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: (isConfirming || confirmingId != null)
                        ? null
                        : () => confirmerDepart(v),
                    icon: isConfirming
                        ? const SizedBox(
                            width: 17,
                            height: 17,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.logout, size: 17),
                    label: const Text(
                      "Confirmer départ",
                      maxLines: 1,
                      style: TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF214FE5),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(
                        0xFF214FE5,
                      ).withValues(alpha: 0.5),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget carteVisiteConfirmee(Visiteur v) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFEDE7FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "${v.prenom.isNotEmpty ? v.nom[0] : ""}${v.nom.isNotEmpty ? v.prenom[0] : ""}"
                  .toUpperCase(),
              style: const TextStyle(
                color: Color(0xFF0645D8),
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${v.nom} ${v.prenom}",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF10243F),
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 13,
                      color: Color(0xFF4B5670),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        "${v.heureArr ?? "--:--"} → ${v.heureDep ?? "--:--"}",
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF4B5670),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE9E9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.circle, color: Color(0xFFB3261E), size: 8),
                SizedBox(width: 4),
                Text(
                  "Visite terminée",
                  style: TextStyle(
                    color: Color(0xFFB3261E),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = stats["total_visiteurs"] ?? 0;
    final presents = stats["sur_site"] ?? 0;

    return RefreshIndicator(
      onRefresh: () => chargerDonnees(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 25),
        children: [
          Row(
            children: [
              statistique(valeur: "$total"),
              const SizedBox(width: 9),
              statistique(valeur: "$presents", bleu: true),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: searchController,
            onChanged: (value) => setState(() => search = value),
            decoration: InputDecoration(
              hintText: "Rechercher par nom et prénom",
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.cancel_outlined),
                onPressed: () {
                  searchController.clear();
                  setState(() => search = '');
                },
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 17),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 42),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCE8FF),
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Aujourd'hui",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCE8FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "$presents visite(s) en cours",
                  style: const TextStyle(
                    color: Color(0xFF0645D8),
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (loading)
            const Padding(
              padding: EdgeInsets.all(35),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (visiteursFiltres.isEmpty)
            const Padding(
              padding: EdgeInsets.all(35),
              child: Center(
                child: Text(
                  "Aucune visite présente.",
                  style: TextStyle(color: Colors.black54),
                ),
              ),
            )
          else
            ...visiteursFiltres.map(carteVisiteur),

          const SizedBox(height: 22),

          Row(
            children: [
              // Container(
              //   padding: const EdgeInsets.all(9),
              //   decoration: BoxDecoration(
              //     color: const Color(0xFFDCE8FF),
              //     borderRadius: BorderRadius.circular(11),
              //   ),
              // ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 250, 202, 199),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "${visiteursFiltress.length} visite(s) terminée(s)",
                  style: const TextStyle(
                    color: Color(0xFFB3261E),
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (loading)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            ...visiteursFiltress.map(carteVisiteConfirmee),
        ],
      ),
    );
  }
}
