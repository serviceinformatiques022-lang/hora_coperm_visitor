// Composants du design system « PAC-CI Mobile », adaptés aux visites.
// À terme, ils doivent vivre dans le package partagé `pac_ci_ui`.
import 'package:flutter/material.dart';

import '../models/visiteur.dart';
import '../theme/tokens.dart';

/// Statuts d'une visite, affichés par [StatusBadge].
enum VisitStatus { enCours, depassee, terminee, departAuto }

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});
  final VisitStatus status;

  static const _map = {
    VisitStatus.enCours: ('En cours', PacColors.primarySoft, PacColors.primary),
    VisitStatus.depassee:
        ('Plus de 8 h', PacColors.dangerSoft, PacColors.dangerStrong),
    VisitStatus.terminee:
        ('Terminée', PacColors.successSoft, PacColors.successStrong),
    VisitStatus.departAuto:
        ('Départ auto', PacColors.warningSoft, PacColors.warningStrong),
  };

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = _map[status]!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: PacSpace.s2, vertical: 2),
      decoration: BoxDecoration(
          color: bg, borderRadius: BorderRadius.circular(PacRadius.sm)),
      child: Text(label,
          style: PacText.caption.copyWith(color: fg, fontWeight: FontWeight.w600)),
    );
  }
}

/// Motif signature : bandeau `primary` sous l'AppBar, sur lequel repose
/// la première carte de l'écran.
class ExtendedHeader extends StatelessWidget {
  const ExtendedHeader({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Container(height: PacSpace.s8 + 24, color: PacColors.primary),
      Padding(
        padding: const EdgeInsets.fromLTRB(PacSpace.s4, PacSpace.s2, PacSpace.s4, 0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: PacColors.surface,
            borderRadius: BorderRadius.circular(PacRadius.lg),
            boxShadow: PacShadow.raised,
          ),
          child: Padding(padding: const EdgeInsets.all(PacSpace.s4), child: child),
        ),
      ),
    ]);
  }
}

/// Titre de page posé dans l'[ExtendedHeader] : fil d'Ariane + titre `display`.
class PageTitle extends StatelessWidget {
  const PageTitle({super.key, required this.breadcrumb, required this.title});
  final String breadcrumb;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(breadcrumb, style: PacText.caption.copyWith(color: PacColors.inkMuted)),
      const SizedBox(height: PacSpace.s1),
      Text(title, style: PacText.display.copyWith(color: PacColors.ink)),
    ]);
  }
}

/// Carte de section : `overline` optionnel, titre `heading`, contenu à bords pleins.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    this.overline,
    required this.title,
    required this.children,
  });
  final String? overline;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: PacColors.surface,
        borderRadius: BorderRadius.circular(PacRadius.lg),
        border: Border.all(color: PacColors.border),
        boxShadow: PacShadow.card,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
              PacSpace.s4, PacSpace.s4, PacSpace.s4, PacSpace.s3),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (overline != null)
              Text(overline!.toUpperCase(),
                  style: PacText.overline.copyWith(color: PacColors.inkMuted)),
            Text(title, style: PacText.heading.copyWith(color: PacColors.ink)),
          ]),
        ),
        const Divider(),
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const Divider(),
          children[i],
        ],
      ]),
    );
  }
}

/// Message centré dans une carte (chargement, liste vide).
class CardMessage extends StatelessWidget {
  const CardMessage(this.text, {super.key, this.loading = false});
  final String text;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(PacSpace.s6),
      child: Center(
        child: loading
            ? const SizedBox(
                width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
            : Text(text,
                textAlign: TextAlign.center,
                style: PacText.body.copyWith(color: PacColors.inkMuted)),
      ),
    );
  }
}

/// Tuile d'un visiteur, sur le modèle de PresenceTile :
/// NOM Prénom, détail en `caption`, heures en `numeric` ou badge à droite.
class VisiteurTile extends StatelessWidget {
  const VisiteurTile({
    super.key,
    required this.visiteur,
    required this.status,
    this.onTap,
    this.action,
  });
  final Visiteur visiteur;
  final VisitStatus status;
  final VoidCallback? onTap;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final v = visiteur;
    final personnes = "${v.nbrVisiteur} personne${v.nbrVisiteur > 1 ? "s" : ""}";
    final enCours =
        status == VisitStatus.enCours || status == VisitStatus.depassee;

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: PacSize.tileMinHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: PacSpace.s4, vertical: PacSpace.s3),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(v.nomComplet,
                      style: PacText.bodyStrong.copyWith(color: PacColors.inkBody)),
                  const SizedBox(height: 2),
                  Text(
                    v.motif.isEmpty ? personnes : "$personnes · ${v.motif}",
                    style: PacText.caption.copyWith(color: PacColors.inkMuted),
                  ),
                ]),
              ),
              const SizedBox(width: PacSpace.s3),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(
                  enCours
                      ? (v.heureArr ?? "--:--")
                      : "${v.heureArr ?? "--:--"} → ${v.heureDep ?? "--:--"}",
                  style: PacText.numeric.copyWith(color: PacColors.inkBody),
                ),
                const SizedBox(height: 2),
                if (enCours || status == VisitStatus.departAuto)
                  StatusBadge(status)
                else
                  Text(v.duree,
                      style: PacText.caption.copyWith(color: PacColors.inkMuted)),
              ]),
            ]),
            if (action != null) ...[
              const SizedBox(height: PacSpace.s3),
              action!,
            ],
          ]),
        ),
      ),
    );
  }
}

/// Champ à libellé toujours visible au-dessus.
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.field});
  final String label;
  final Widget field;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: PacText.label.copyWith(color: PacColors.inkBody)),
      const SizedBox(height: PacSpace.s2),
      field,
    ]);
  }
}

/// Affiche un message en bas d'écran ; `erreur` ajoute l'icône d'alerte.
void showPacMessage(BuildContext context, String message, {bool erreur = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Row(children: [
        Icon(erreur ? Icons.error_outline : Icons.check_circle_outline,
            color: erreur ? PacColors.dangerSoft : PacColors.successSoft, size: 20),
        const SizedBox(width: PacSpace.s3),
        Expanded(child: Text(message)),
      ]),
      duration: Duration(seconds: erreur ? 5 : 3),
    ));
}

/// Date longue en français : « 15 décembre 2026 ».
String dateLongueFr(DateTime d) {
  const mois = [
    'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
    'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre',
  ];
  return "${d.day} ${mois[d.month - 1]} ${d.year}";
}
