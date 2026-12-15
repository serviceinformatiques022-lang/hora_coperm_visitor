import 'package:flutter/material.dart';
import '../models/visiteur.dart';
import '../services/api_service.dart';
import '../theme/tokens.dart';
import '../widgets/pac_widgets.dart';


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
      showPacMessage(context,
          "Chargement impossible. Vérifiez la connexion puis tirez pour actualiser.",
          erreur: true);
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
      showDragHandle: true,
      builder: (_) => _DetailsSheet(visiteur: v),
    );
  }

  @override
  Widget build(BuildContext context) {
    final liste = visiteursFiltress;

    return RefreshIndicator(
      onRefresh: chargerDonnees,
      child: ListView(
        padding: const EdgeInsets.only(bottom: PacSpace.s6),
        children: [
          ExtendedHeader(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              PageTitle(
                breadcrumb: "Aujourd'hui · ${dateLongueFr(DateTime.now())}",
                title: "Visites terminées",
              ),
              const SizedBox(height: PacSpace.s4),
              TextField(
                controller: searchController,
                onChanged: (value) => setState(() => search = value),
                decoration: InputDecoration(
                  hintText: "Rechercher un nom ou une pièce",
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: search.isEmpty
                      ? null
                      : IconButton(
                          tooltip: "Effacer",
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: () {
                            searchController.clear();
                            setState(() => search = '');
                          },
                        ),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(PacSpace.s4),
            child: SectionCard(
              overline: "${liste.length} visite(s)",
              title: "Départs enregistrés aujourd'hui",
              children: loading
                  ? const [CardMessage("", loading: true)]
                  : liste.isEmpty
                      ? [
                          CardMessage(search.isEmpty
                              ? "Aucune visite terminée aujourd'hui."
                              : "Aucune visite ne correspond à « $search ».")
                        ]
                      : [
                          for (final v in liste)
                            VisiteurTile(
                              visiteur: v,
                              status: v.departAuto
                                  ? VisitStatus.departAuto
                                  : VisitStatus.terminee,
                              onTap: () => _ouvrirDetails(v),
                            ),
                        ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsSheet extends StatelessWidget {
  final Visiteur visiteur;
  const _DetailsSheet({required this.visiteur});

  Widget _row(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: PacSpace.s2),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 20, color: PacColors.inkMuted),
        const SizedBox(width: PacSpace.s3),
        Expanded(
          child: Text(label, style: PacText.caption.copyWith(color: PacColors.inkMuted)),
        ),
        Expanded(
          flex: 2,
          child: Text(value.isEmpty ? "—" : value,
              style: PacText.bodyStrong.copyWith(color: PacColors.inkBody)),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final v = visiteur;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(PacSpace.s4, 0, PacSpace.s4, PacSpace.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Expanded(
                child: Text(v.nomComplet, style: PacText.title.copyWith(color: PacColors.ink)),
              ),
              StatusBadge(
                  v.departAuto ? VisitStatus.departAuto : VisitStatus.terminee),
            ]),
            const SizedBox(height: PacSpace.s4),
            const Divider(),
            const SizedBox(height: PacSpace.s2),
            _row("Numéro de pièce", v.cni, Icons.fingerprint),
            _row("Téléphone", v.telephone, Icons.phone_outlined),
            _row("Nombre de visiteurs", "${v.nbrVisiteur}", Icons.groups_outlined),
            _row("Date", v.date, Icons.calendar_month_outlined),
            _row("Arrivée", v.heureArr ?? "--:--", Icons.login_outlined),
            _row("Départ", v.heureDep ?? "--:--", Icons.logout_outlined),
            _row("Durée", v.duree, Icons.timer_outlined),
            _row("Motif", v.motif, Icons.description_outlined),
            const SizedBox(height: PacSpace.s4),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Fermer"),
            ),
          ],
        ),
      ),
    );
  }
}
