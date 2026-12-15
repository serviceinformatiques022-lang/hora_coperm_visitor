import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';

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

  void rechercherVisiteur(String value) {
    debounce?.cancel();
    setState(() {
      searchMessage = null;
      _searchSuccess = null;
    });

    if (value.trim().length < 5) return;

    debounce = Timer(const Duration(milliseconds: 600), () async {
      if (!mounted) return;
      setState(() => loadingSearch = true);

      try {
        final visiteur = await ApiService.rechercherCni(value.trim());
        if (!mounted || cniController.text.trim() != value.trim()) return;

        if (visiteur != null) {
          setState(() {
            nomController.text = visiteur["nom"] ?? "";
            prenomController.text = visiteur["prenom"] ?? "";
            telephoneController.text = visiteur["telephone"] ?? "";
            searchMessage = "Visiteur retrouvé. Informations renseignées.";
            _searchSuccess = true;
          });
        } else {
          setState(() {
            nomController.clear();
            prenomController.clear();
            telephoneController.clear();
            searchMessage = "Nouveau visiteur. Veuillez remplir les champs.";
            _searchSuccess = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            searchMessage = "Recherche impossible.";
            _searchSuccess = null;
          });
        }
      } finally {
        if (mounted) setState(() => loadingSearch = false);
      }
    });
  }

  void viderFormulaire() {
    nomController.clear();
    prenomController.clear();
    cniController.clear();
    telephoneController.clear();
    motifController.clear();
    nbrController.text = "1";
    setState(() {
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez remplir tous les champs (Nombre >= 1)."),
          backgroundColor: Colors.red,
        ),
      );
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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result["message"] ?? "Visiteur enregistré avec succès."),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      viderFormulaire();

      if (!ajouterNouveau) {
        widget.onSaved();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur : $e"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget champ({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool obligatoire = true,
    TextInputType keyboardType = TextInputType.text,
    Function(String)? onChanged,
    List<TextInputFormatter>? formatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF384155),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 7),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          onChanged: onChanged,
          inputFormatters: formatters,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 19, color: const Color(0xFF555E72)),
            filled: true,
            fillColor: const Color(0xFFEEF2FF),
            contentPadding: const EdgeInsets.symmetric(vertical: 17),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 5, 18, 25),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03), blurRadius: 7),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.assignment_ind_outlined,
                        color: Color(0xFF0645D8), size: 21),
                    SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        "Informations visiteur",
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                    ),
                    Text("* Requis",
                        style: TextStyle(color: Colors.red, fontSize: 11)),
                  ],
                ),
                const SizedBox(height: 20),
                const Text("Numéro de la pièce",
                    style: TextStyle(fontSize: 12)),
                const SizedBox(height: 7),
                TextField(
                  controller: cniController,
                  onChanged: rechercherVisiteur,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.fingerprint, size: 19),
                    suffixIcon: loadingSearch
                        ? const Padding(
                            padding: EdgeInsets.all(13),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFFEEF2FF),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                if (searchMessage != null) ...[
                  const SizedBox(height: 7),
                  Text(
                    searchMessage!,
                    style: TextStyle(
                      fontSize: 11,
                      color: _searchSuccess == true
                          ? Colors.green
                          : (_searchSuccess == false
                              ? Colors.blueGrey
                              : Colors.red),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                champ(
                    label: "Nom",
                    controller: nomController,
                    icon: Icons.badge_outlined),
                const SizedBox(height: 18),
                champ(
                    label: "Prénom",
                    controller: prenomController,
                    icon: Icons.person_outline),
                const SizedBox(height: 18),
                champ(
                  label: "Numéro de téléphone",
                  controller: telephoneController,
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 18),
                champ(
                  label: "Nombre de visiteurs",
                  controller: nbrController,
                  icon: Icons.groups_outlined,
                  keyboardType: TextInputType.number,
                  formatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                const SizedBox(height: 18),
                champ(
                    label: "Motif de la visite",
                    controller: motifController,
                    icon: Icons.description_outlined),
              ],
            ),
          ),
          const SizedBox(height: 30),
          SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              onPressed: saving ? null : () => enregistrer(),
              icon: saving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : const Icon(Icons.check_circle_outline),
              label: const Text("Enregistrer",
                  style: TextStyle(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF214FE5),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              onPressed:
                  saving ? null : () => enregistrer(ajouterNouveau: true),
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text(
                "Enregistrer et ajouter à nouveau",
                style: TextStyle(
                    color: Color(0xFF18243A),
                    fontWeight: FontWeight.w600,
                    fontSize: 13),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDCE4FF),
                foregroundColor: const Color(0xFF18243A),
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}