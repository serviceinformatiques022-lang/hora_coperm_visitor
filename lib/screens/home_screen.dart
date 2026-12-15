import 'dart:async';

import 'package:flutter/material.dart';
import '../models/visiteur.dart';
import '../services/api_service.dart';
import '../theme/tokens.dart';
import '../widgets/pac_widgets.dart';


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

  /// Rafraîchit l'écran chaque minute : une visite peut franchir les 8 h.
  Timer? _horloge;

  @override
  void initState() {
    super.initState();
    chargerDonnees();
    _horloge = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _horloge?.cancel();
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
        showPacMessage(context, successMessage);
      }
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

  /// Demande à l'agent d'accueil de vérifier la restitution des documents
  /// (pièce d'identité, badge…) avant d'enregistrer le départ.
  Future<bool> _demanderConfirmationDepart(Visiteur visiteur) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: PacColors.surface,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PacRadius.xl)),
        title: Text("Confirmer le départ", style: PacText.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(visiteur.nomComplet,
                style: PacText.bodyStrong.copyWith(color: PacColors.ink)),
            Text(visiteur.cni,
                style: PacText.numeric.copyWith(color: PacColors.inkMuted)),
            const SizedBox(height: PacSpace.s4),
            Container(
              padding: const EdgeInsets.all(PacSpace.s4),
              decoration: BoxDecoration(
                color: PacColors.warningSoft,
                borderRadius: BorderRadius.circular(PacRadius.lg),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.badge_outlined,
                      color: PacColors.warningStrong, size: 28),
                  const SizedBox(width: PacSpace.s3),
                  Expanded(
                    child: Text(
                      "Assurez-vous d'avoir restitué au visiteur tous les "
                      "documents récupérés à l'accueil (pièce d'identité, "
                      "badge…) avant de confirmer son départ.",
                      style: PacText.heading.copyWith(color: PacColors.warningStrong),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text("Annuler"),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text("Documents restitués, confirmer"),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> confirmerDepart(Visiteur visiteur) async {
    if (confirmingId != null) return;
    if (!await _demanderConfirmationDepart(visiteur)) return;
    if (!mounted || confirmingId != null) return;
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
      showPacMessage(context,
          "Départ non confirmé : ${e.toString().replaceFirst('Exception: ', '')}",
          erreur: true);
    }
  }

  Widget _statistique(String valeur, String libelle) {
    return Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(valeur,
            style: PacText.display.copyWith(
                color: PacColors.ink,
                fontFeatures: const [FontFeature.tabularFigures()])),
        Text(libelle, style: PacText.caption.copyWith(color: PacColors.inkMuted)),
      ]),
    );
  }

  Widget _alerteDepassement(int nombre) {
    final pluriel = nombre > 1;
    return Container(
      padding: const EdgeInsets.all(PacSpace.s3),
      decoration: BoxDecoration(
        color: PacColors.dangerSoft,
        borderRadius: BorderRadius.circular(PacRadius.lg),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.schedule, color: PacColors.dangerStrong, size: 22),
        const SizedBox(width: PacSpace.s3),
        Expanded(
          child: Text(
            "$nombre visiteur${pluriel ? "s" : ""} sur site depuis plus de 8 h, "
            "la durée de la journée de travail : confirmez ${pluriel ? "leur" : "son"} "
            "départ.",
            style: PacText.bodyStrong.copyWith(color: PacColors.dangerStrong),
          ),
        ),
      ]),
    );
  }

  Widget _boutonDepart(Visiteur v) {
    final isConfirming = confirmingId == v.id;
    return OutlinedButton.icon(
      onPressed: confirmingId != null ? null : () => confirmerDepart(v),
      icon: isConfirming
          ? const SizedBox(
              width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.logout, size: 20),
      label: const Text("Confirmer le départ"),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = stats["total_visiteurs"] ?? 0;
    final presents = stats["sur_site"] ?? 0;
    final maintenant = DateTime.now();
    // Les visites qui dépassent 8 h d'abord : leur départ est à confirmer en priorité.
    final actifs = [
      ...visiteursFiltres.where((v) => v.depasseDureeMax(maintenant)),
      ...visiteursFiltres.where((v) => !v.depasseDureeMax(maintenant)),
    ];
    final depassees = visiteurs.where((v) => v.depasseDureeMax(maintenant)).length;
    final terminees = visiteursFiltress;

    return RefreshIndicator(
      onRefresh: () => chargerDonnees(),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 88),
        children: [
          ExtendedHeader(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              PageTitle(
                breadcrumb: "Aujourd'hui · ${dateLongueFr(DateTime.now())}",
                title: "Visites en cours",
              ),
              const SizedBox(height: PacSpace.s4),
              Row(children: [
                _statistique("$presents", "Sur site"),
                _statistique("$total", "Enregistrées aujourd'hui"),
              ]),
              if (depassees > 0) ...[
                const SizedBox(height: PacSpace.s4),
                _alerteDepassement(depassees),
              ],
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
              overline: "$presents en cours",
              title: "Visiteurs sur site",
              children: loading
                  ? const [CardMessage("", loading: true)]
                  : actifs.isEmpty
                      ? [
                          CardMessage(search.isEmpty
                              ? "Aucun visiteur sur site."
                              : "Aucun visiteur ne correspond à « $search ».")
                        ]
                      : [
                          for (final v in actifs)
                            VisiteurTile(
                              visiteur: v,
                              status: v.depasseDureeMax(maintenant)
                                  ? VisitStatus.depassee
                                  : VisitStatus.enCours,
                              action: _boutonDepart(v),
                            ),
                        ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: PacSpace.s4),
            child: SectionCard(
              overline: "${terminees.length} terminée(s)",
              title: "Derniers départs",
              children: loading
                  ? const [CardMessage("", loading: true)]
                  : terminees.isEmpty
                      ? const [CardMessage("Aucun départ enregistré aujourd'hui.")]
                      : [
                          for (final v in terminees)
                            VisiteurTile(
                                visiteur: v,
                                status: v.departAuto
                                    ? VisitStatus.departAuto
                                    : VisitStatus.terminee),
                        ],
            ),
          ),
        ],
      ),
    );
  }
}
