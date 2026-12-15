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

  /// Longueur minimale avant de proposer des suggestions (même seuil que l'API).
  static const _longueurMinCni = 3;

  /// Vrai quand nom / prénom / téléphone viennent de la recherche : on ne les
  /// efface alors que si le numéro change, jamais une saisie faite à la main.
  bool _autoRempli = false;

  /// Numéro de la dernière recherche lancée : une réponse plus ancienne est ignorée.
  int _rechercheId = 0;

  /// Visiteurs déjà venus dont le numéro commence par la saisie.
  List<Map<String, dynamic>> suggestions = [];

  void rechercherVisiteur(String value) {
    debounce?.cancel();
    final cni = value.trim();

    if (_autoRempli) {
      nomController.clear();
      prenomController.clear();
      telephoneController.clear();
      _autoRempli = false;
    }
    _rechercheId++;
    setState(() {
      searchMessage = null;
      _searchSuccess = null;
      loadingSearch = false;
      suggestions = [];
    });

    if (cni.length < _longueurMinCni) return;

    debounce = Timer(const Duration(milliseconds: 300), () => _suggerer(cni));
  }

  bool _memeNumero(Map<String, dynamic> v, String cni) =>
      (v["num_cni"]?.toString() ?? "").trim().toUpperCase() == cni.toUpperCase();

  /// Interroge `search-cni` : remplit directement si le numéro saisi est connu,
  /// sinon propose les numéros qui commencent par la saisie.
  Future<void> _suggerer(String cni) async {
    if (!mounted) return;
    final id = ++_rechercheId;
    setState(() => loadingSearch = true);

    try {
      final resultats = await ApiService.rechercherCniParDebut(cni);
      if (!mounted || id != _rechercheId) return;

      final exact = resultats.where((v) => _memeNumero(v, cni)).firstOrNull;
      if (exact != null) {
        _remplir(exact);
        return;
      }
      setState(() {
        suggestions = resultats;
        if (resultats.isEmpty && cni.length >= 5) {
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

  /// Validation du champ : recherche exacte, utile si le numéro n'est pas
  /// dans les suggestions (plus de 8 numéros commençant pareil).
  Future<void> rechercherExact(String value) async {
    debounce?.cancel();
    final cni = value.trim();
    if (cni.isEmpty || _autoRempli) return;
    final id = ++_rechercheId;
    setState(() => loadingSearch = true);
    try {
      final visiteur = await ApiService.rechercherCni(cni);
      if (!mounted || id != _rechercheId) return;
      if (visiteur != null) {
        _remplir(visiteur);
      } else {
        setState(() {
          suggestions = [];
          searchMessage =
              "Aucun visiteur avec ce numéro : remplissez les champs ci-dessous.";
          _searchSuccess = false;
        });
      }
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

  /// Remplit le formulaire avec un visiteur déjà venu (suggestion touchée ou numéro exact).
  void _remplir(Map<String, dynamic> visiteur) {
    debounce?.cancel();
    _rechercheId++;
    final cni = visiteur["num_cni"]?.toString() ?? cniController.text;
    cniController.value = TextEditingValue(
      text: cni,
      selection: TextSelection.collapsed(offset: cni.length),
    );
    setState(() {
      nomController.text = visiteur["nom"]?.toString() ?? "";
      prenomController.text = visiteur["prenom"]?.toString() ?? "";
      telephoneController.text = visiteur["telephone"]?.toString() ?? "";
      _autoRempli = true;
      suggestions = [];
      loadingSearch = false;
      searchMessage = "Visiteur déjà venu : informations renseignées.";
      _searchSuccess = true;
    });
  }

  Widget _listeSuggestions() {
    return Container(
      margin: const EdgeInsets.only(top: PacSpace.s1),
      decoration: BoxDecoration(
        color: PacColors.surface,
        borderRadius: BorderRadius.circular(PacRadius.md),
        border: Border.all(color: PacColors.border),
        boxShadow: PacShadow.raised,
      ),
      child: Column(children: [
        for (var i = 0; i < suggestions.length; i++) ...[
          if (i > 0) const Divider(),
          InkWell(
            onTap: () => _remplir(suggestions[i]),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: PacSize.controlHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: PacSpace.s3, vertical: PacSpace.s2),
                child: Row(children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(suggestions[i]["num_cni"]?.toString() ?? "",
                            style: PacText.numeric.copyWith(color: PacColors.inkBody)),
                        Text(
                          "${(suggestions[i]["nom"]?.toString() ?? "").toUpperCase()} "
                          "${suggestions[i]["prenom"] ?? ""}",
                          style: PacText.caption.copyWith(color: PacColors.inkMuted),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.north_west, size: 18, color: PacColors.inkMuted),
                ]),
              ),
            ),
          ),
        ],
      ]),
    );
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
      suggestions = [];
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
                "Commencez à saisir la pièce d'identité : les visiteurs déjà venus vous sont proposés.",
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
                    onSubmitted: rechercherExact,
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
                  if (suggestions.isNotEmpty) _listeSuggestions(),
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
