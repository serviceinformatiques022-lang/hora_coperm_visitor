class Visiteur {
  final int id;
  final String nom;
  final String prenom;
  final String cni;
  final String telephone;
  final String? heureArr;
  final String? heureDep;
  final String motif;
  final String date;
  final int nbrVisiteur;

  /// Départ enregistré par la clôture automatique du serveur, pas par l'accueil.
  final bool departAuto;

  /// Durée maximale d'une visite : la journée de travail (8 h).
  static const dureeMax = Duration(hours: 8);

  Visiteur({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.cni,
    required this.telephone,
    this.heureArr,
    this.heureDep,
    required this.motif,
    required this.date,
    required this.nbrVisiteur,
    this.departAuto = false,
  });

  factory Visiteur.fromJson(Map<String, dynamic> json) {
    return Visiteur(
      id: json["id"] ?? 0,
      nom: json["nom"] ?? "",
      prenom: json["prenom"] ?? "",
      cni: json["num_cni"] ?? "",
      telephone: json["telephone"] ?? "",
      heureArr: json["heure_arr"],
      heureDep: json["heure_dep"],
      motif: json["motif"] ?? "",
      date: json["date"] ?? "",
      nbrVisiteur: int.tryParse("${json["nbr_visiteur"] ?? "1"}") ?? 1,
      departAuto: json["depart_auto"] == true,
    );
  }

  bool get estSurSite => heureDep == null;

  /// Date et heure d'arrivée, ou null si elles sont illisibles.
  DateTime? get arrivee {
    final jour = DateTime.tryParse(date.trim());
    final parts = (heureArr ?? "").split(":");
    if (jour == null || parts.length < 2) return null;
    final h = int.tryParse(parts[0]), m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return DateTime(jour.year, jour.month, jour.day, h, m);
  }

  /// Temps passé sur site à [maintenant], pour une visite en cours.
  Duration? tempsSurSite(DateTime maintenant) {
    final a = arrivee;
    if (a == null || !estSurSite) return null;
    final d = maintenant.difference(a);
    return d.isNegative ? Duration.zero : d;
  }

  /// Visite en cours depuis la durée maximale ou plus : le départ doit être confirmé.
  bool depasseDureeMax(DateTime maintenant) =>
      (tempsSurSite(maintenant) ?? Duration.zero) >= dureeMax;

  /// « OULAI Kennest » : nom de famille en capitales, comme sur le web.
  String get nomComplet => "${nom.toUpperCase()} $prenom".trim();

  String get duree {
    if (heureArr == null || heureDep == null) return "-";
    try {
      final arrParts = heureArr!.split(":");
      final depParts = heureDep!.split(":");
      final arr = int.parse(arrParts[0]) * 60 + int.parse(arrParts[1]);
      final dep = int.parse(depParts[0]) * 60 + int.parse(depParts[1]);
      final duree = (dep - arr).clamp(0, 99999);
      return "${duree ~/ 60} h ${duree % 60} min";
    } catch (_) {
      return "-";
    }
  }
}