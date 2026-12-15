import 'package:flutter/material.dart';
import '../models/visiteur.dart';
import '../services/api_service.dart';


class VisitesConfirmeesScreen extends StatefulWidget {
  const VisitesConfirmeesScreen({super.key});

  @override
  State<VisitesConfirmeesScreen> createState() =>
      VisitesConfirmeesScreenState();
}

class VisitesConfirmeesScreenState extends State<VisitesConfirmeesScreen> {
  final TextEditingController searchController = TextEditingController();

  List<Visiteur> visiteurs = [];
  bool loading = true;
  String search = '';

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

  Future<void> chargerDonnees() async {
    if (mounted) setState(() => loading = true);
    try {
      final results = await ApiService.visiteursConfirmes();
      if (!mounted) return;
      setState(() {
        visiteurs = results.map((e) => Visiteur.fromJson(e)).toList();
        loading = false;
      });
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

  List<Visiteur> get visiteursDuJour {
    return visiteurs.where((v) => _estAujourdhui(v.date)).toList();
  }

  List<Visiteur> get visiteursFiltress {
    final base = visiteursDuJour;
    if (search.trim().isEmpty) return base;
    final q = search.toLowerCase();
    return base.where((v) {
      final nom = "${v.nom} ${v.prenom}".toLowerCase();
      return nom.contains(q) || v.cni.toLowerCase().contains(q);
    }).toList();
  }

  void _ouvrirDetails(Visiteur v) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DetailsSheet(visiteur: v),
    );
  }

  Widget carteVisiteur(Visiteur v) {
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
                  color: const Color(0xFFEDE7FF),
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
                        const Icon(Icons.groups_outlined,
                            size: 14, color: Color(0xFF4B5670)),
                        const SizedBox(width: 4),
                        Text(
                          "${v.nbrVisiteur} personne${v.nbrVisiteur > 1 ? "s" : ""}",
                          style: const TextStyle(
                              fontSize: 11, color: Color(0xFF4B5670)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE9E9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.circle, color: Color(0xFFB3261E), size: 9),
                    SizedBox(width: 5),
                    Text("Départ confirmé",
                        style: TextStyle(
                            color: Color(0xFFB3261E), fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 9),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.access_time,
                          size: 16, color: Color(0xFF0645D8)),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          "${v.heureArr ?? "--:--"} → ${v.heureDep ?? "--:--"}",
                          style: const TextStyle(fontSize: 11),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 46,
                child: OutlinedButton.icon(
                  onPressed: () => _ouvrirDetails(v),
                  icon: const Icon(Icons.info_outline, size: 17),
                  label: const Text(
                    "Détails",
                    style: TextStyle(fontSize: 12),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF214FE5),
                    side: const BorderSide(color: Color(0xFF214FE5)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: chargerDonnees,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 25),
        children: [
          TextField(
            controller: searchController,
            onChanged: (value) => setState(() => search = value),
            decoration: InputDecoration(
              hintText: "Rechercher un visiteur",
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
          const SizedBox(height: 22),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE7FF),
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Visites Terminées",
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.bold)),
                    Text("Départs enregistrés aujourd'hui",
                        style:
                            TextStyle(fontSize: 11, color: Colors.black54)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE7FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "${visiteursFiltress.length} visite(s)",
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
          else if (visiteursFiltress.isEmpty)
            const Padding(
              padding: EdgeInsets.all(35),
              child: Center(
                child: Text("Aucune visite Terminées aujourd'hui.",
                    style: TextStyle(color: Colors.black54)),
              ),
            )
          else
            ...visiteursFiltress.map(carteVisiteur),
        ],
      ),
    );
  }
}

class _DetailsSheet extends StatelessWidget {
  final Visiteur visiteur;
  const _DetailsSheet({required this.visiteur});

  Widget _row(String label, String value, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: const Color(0xFF4B5670)),
            const SizedBox(width: 8),
          ],
          SizedBox(
            width: 130,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF4B5670),
                    fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF10243F),
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 45,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDE7FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    "${visiteur.prenom.isNotEmpty ? visiteur.nom[0] : ""}${visiteur.nom.isNotEmpty ? visiteur.prenom[0] : ""}"
                        .toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF0645D8),
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${visiteur.prenom} ${visiteur.nom}",
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF10243F)),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE9E9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text("Départ confirmé",
                            style: TextStyle(
                                color: Color(0xFFB3261E),
                                fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(height: 1),
            const SizedBox(height: 10),
            _row("Numéro de pièce", visiteur.cni,
                icon: Icons.fingerprint),
            _row("Téléphone", visiteur.telephone,
                icon: Icons.phone_outlined),
            _row("Nombre de visiteurs", "${visiteur.nbrVisiteur}",
                icon: Icons.groups_outlined),
            _row("Date", visiteur.date, icon: Icons.calendar_today_outlined),
            _row("Heure d'arrivée", visiteur.heureArr ?? "--:--",
                icon: Icons.login_outlined),
            _row("Heure de départ", visiteur.heureDep ?? "--:--",
                icon: Icons.logout_outlined),
            _row("Durée", visiteur.duree, icon: Icons.timer_outlined),
            _row("Motif", visiteur.motif, icon: Icons.description_outlined),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF214FE5),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Fermer",
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}