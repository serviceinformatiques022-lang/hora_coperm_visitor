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
    );
  }

  bool get estSurSite => heureDep == null;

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