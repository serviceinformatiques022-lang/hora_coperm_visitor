import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../theme/tokens.dart';
import '../widgets/pac_widgets.dart';

class AddVisiteurScreen extends StatefulWidget {
  final VoidCallback onSaved;

  const AddVisiteurScreen({super.key, required this.onSaved});

  @override
  State<AddVisiteurScreen> createState() => _AddVisiteurScreenState();
}

class _AddVisiteurScreenState extends State<AddVisiteurScreen> {
  final nomController = TextEditingController();
  final prenomController = TextEditingController();
  final cniController = TextEditingController();
  final telephoneController = TextEditingController();
  final motifController = TextEditingController();
  final nbrController = TextEditingController(text: "1");

  Timer? debounce;
  bool loadingSearch = false;
  bool saving = false;
  String? searchMessage;
  bool? _searchSuccess;

  @override
  void dispose() {
    debounce?.cancel();
    nomController.dispose();
    prenomController.dispose();
    cniController.dispose();
    telephoneController.dispose();
    motifController.dispose();
    nbrController.dispose();
    super.dispose();
  }

  /// Longueur minimale avant d'interroger l'API (correspondance exacte côté serveur).
  static const _longueurMinCni = 5;

  /// Vrai quand nom / prénom / téléphone viennent de la recherche : on ne les
  /// efface alors que si le numéro change, jamais une saisie faite à la main.
  bool _autoRempli = false;

  /// Numéro de la dernière recherche lancée : une réponse plus ancienne est ignorée.
  int _rechercheId = 0;

  void rechercherVisiteur(String value, {bool immediate = false}) {
    debounce?.cancel();
    final cni = value.trim();

    if (_autoRempli) {
      nomController.clear();
      prenomController.clear();
      telephoneController.clear();
      _autoRempli = false;
    }
    setState(() {
      searchMessage = null;
      _searchSuccess = null;
      loadingSearch = false;
    });

    if (cni.length < _longueurMinCni) return;

    debounce = Timer(
      immediate ? Duration.zero : const Duration(milliseconds: 500),
      () => _lancerRecherche(cni),
    );
  }

  Future<void> _lancerRecherche(String cni) async {
    if (!mounted) return;
    final id = ++_rechercheId;
    setState(() => loadingSearch = true);

    try {
      final visiteur = await ApiService.rechercherCni(cni);
      if (!mounted || id != _rechercheId) return;

      setState(() {
        if (visiteur != null) {
          nomController.text = visiteur["nom"]?.toString() ?? "";
          prenomController.text = visiteur["prenom"]?.toString() ?? "";
          telephoneController.text = visiteur["telephone"]?.toString() ?? "";
          _autoRempli = true;
          searchMessage = "Visiteur déjà venu : informations renseignées.";
          _searchSuccess = true;
        } else {
          searchMessage =
              "Aucun visiteur avec ce numéro : remplissez les champs ci-dessous.";
          _searchSuccess = false;
        }
      });
    } catch (e) {
      if (!mounted || id != _rechercheId) return;
      setState(() {
        searchMessage = "Recherche impossible : $e";
        _searchSuccess = null;
      });
    } finally {
      if (mounted && id == _rechercheId) setState(() => loadingSearch = false);
    }
  }

  void viderFormulaire() {
    debounce?.cancel();
    nomController.clear();
    prenomController.clear();
    cniController.clear();
    telephoneController.clear();
    motifController.clear();
    nbrController.text = "1";
    _autoRempli = false;
    _rechercheId++;
    setState(() {
      loadingSearch = false;
      searchMessage = null;
      _searchSuccess = null;
    });
  }

  Future<void> enregistrer({bool ajouterNouveau = false}) async {
    FocusScope.of(context).unfocus();

    final nbr = int.tryParse(nbrController.text.trim()) ?? 0;

    if (nomController.text.trim().isEmpty ||
        prenomController.text.trim().isEmpty ||
        cniController.text.trim().isEmpty ||
        telephoneController.text.trim().isEmpty ||
        motifController.text.trim().isEmpty ||
        nbr < 1) {
      showPacMessage(context,
          "Remplissez tous les champs. Le nombre de visiteurs doit être au moins 1.",
          erreur: true);
      return;
    }

    setState(() => saving = true);

    try {
      final result = await ApiService.enregistrerVisiteur(
        nom: nomController.text.trim(),
        prenom: prenomController.text.trim(),
        cni: cniController.text.trim(),
        telephone: telephoneController.text.trim(),
        motif: motifController.text.trim(),
        nbrVisiteur: nbr,
      );

      if (!mounted) return;

      showPacMessage(context, result["message"] ?? "Visite enregistrée.");

      viderFormulaire();

      if (!ajouterNouveau) {
        widget.onSaved();
      }
    } catch (e) {
      if (!mounted) return;
      showPacMessage(context,
          "Enregistrement impossible : ${e.toString().replaceFirst('Exception: ', '')}",
          erreur: true);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget champ({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    TextCapitalization capitalization = TextCapitalization.none,
    List<TextInputFormatter>? formatters,
    Widget? suffix,
    TextInputAction action = TextInputAction.next,
  }) {
    return LabeledField(
      label: label,
      field: TextField(
        controller: controller,
        keyboardType: keyboardType,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textCapitalization: capitalization,
        inputFormatters: formatters,
        textInputAction: action,
        style: PacText.body.copyWith(color: PacColors.inkBody),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, size: 20),
          suffixIcon: suffix,
        ),
      ),
    );
  }

  Color get _couleurMessage => switch (_searchSuccess) {
        true => PacColors.successStrong,
        false => PacColors.inkMuted,
        null => PacColors.dangerStrong,
      };

  @override
  Widget build(BuildContext context) {
    const espace = SizedBox(height: PacSpace.s4);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: ListView(
        padding: const EdgeInsets.only(bottom: PacSpace.s6),
        children: [
          ExtendedHeader(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const PageTitle(breadcrumb: "Visiteurs", title: "Nouvelle visite"),
              const SizedBox(height: PacSpace.s2),
              Text(
                "Saisissez la pièce d'identité : un visiteur déjà venu est retrouvé automatiquement.",
                style: PacText.caption.copyWith(color: PacColors.inkMuted),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(PacSpace.s4),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(PacSpace.s4),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text("Informations du visiteur",
                      style: PacText.heading.copyWith(color: PacColors.ink)),
                  Text("Tous les champs sont obligatoires.",
                      style: PacText.caption.copyWith(color: PacColors.inkMuted)),
                  espace,
                  champ(
                    label: "Numéro de la pièce",
                    controller: cniController,
                    icon: Icons.fingerprint,
                    onChanged: rechercherVisiteur,
                    onSubmitted: (v) => rechercherVisiteur(v, immediate: true),
                    capitalization: TextCapitalization.characters,
                    suffix: loadingSearch
                        ? const Padding(
                            padding: EdgeInsets.all(14),
                            child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2)),
                          )
                        : null,
                  ),
                  if (searchMessage != null) ...[
                    const SizedBox(height: PacSpace.s1),
                    Text(searchMessage!,
                        style: PacText.caption.copyWith(color: _couleurMessage)),
                  ],
                  espace,
                  champ(label: "Nom", controller: nomController, icon: Icons.badge_outlined),
                  espace,
                  champ(label: "Prénom", controller: prenomController, icon: Icons.person_outline),
                  espace,
                  champ(
                    label: "Numéro de téléphone",
                    controller: telephoneController,
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  espace,
                  champ(
                    label: "Nombre de visiteurs",
                    controller: nbrController,
                    icon: Icons.groups_outlined,
                    keyboardType: TextInputType.number,
                    formatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  espace,
                  champ(
                    label: "Motif de la visite",
                    controller: motifController,
                    icon: Icons.description_outlined,
                    action: TextInputAction.done,
                  ),
                ]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: PacSpace.s4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              FilledButton.icon(
                onPressed: saving ? null : () => enregistrer(),
                icon: saving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                            color: PacColors.inkDisabled, strokeWidth: 2),
                      )
                    : const Icon(Icons.check, size: 20),
                label: const Text("Enregistrer"),
              ),
              const SizedBox(height: PacSpace.s3),
              OutlinedButton.icon(
                onPressed: saving ? null : () => enregistrer(ajouterNouveau: true),
                icon: const Icon(Icons.person_add_alt_1_outlined, size: 20),
                label: const Text("Enregistrer et en ajouter un autre"),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
