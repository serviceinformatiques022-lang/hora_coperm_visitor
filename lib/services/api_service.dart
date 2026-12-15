import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  /// Définie dans `.env` et injectée avec `--dart-define-from-file=.env`.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://stalling-daylong-scheme.ngrok-free.dev/api',
  );

  static const Map<String, String> headers = {
    "Content-Type": "application/json",
    "Accept": "application/json",
  };

  static Future<Map<String, dynamic>> statistiques() async {
    final response = await http.get(
      Uri.parse("$baseUrl/visiteur/statistiques/"),
      headers: headers,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception("Erreur lors du chargement des statistiques");
  }

  static Future<List<dynamic>> visiteursActifs() async {
    final response = await http.get(
      Uri.parse("$baseUrl/visiteur/actifs/"),
      headers: headers,
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["results"] ?? [];
    }
    throw Exception("Impossible de récupérer les visiteurs");
  }

  static Future<List<dynamic>> visiteursConfirmes() async {
    final response = await http.get(
      Uri.parse("$baseUrl/visiteur/confirmes/"),
      headers: headers,
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["results"] ?? [];
    }
    throw Exception("Impossible de récupérer les visites confirmées");
  }

  static Future<Map<String, dynamic>?> rechercherCni(String cni) async {
    final uri = Uri.parse("$baseUrl/visiteur/by-cni/").replace(
      queryParameters: {"num_cni": cni},
    );
    final response = await http.get(uri, headers: headers);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data["found"] == true) return data["visiteur"];
      return null;
    }
    throw Exception("Erreur lors de la recherche CNI");
  }

  static Future<Map<String, dynamic>> enregistrerVisiteur({
    required String nom,
    required String prenom,
    required String cni,
    required String telephone,
    required String motif,
    required int nbrVisiteur,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/visiteur/visitregister/"),
      headers: headers,
      body: jsonEncode({
        "nom": nom,
        "prenom": prenom,
        "num_cni": cni,
        "telephone": telephone,
        "motif": motif,
        "nbr_visiteur": nbrVisiteur,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) return data;

    if (response.statusCode == 400) {
      final errors = data["errors"];
      if (errors is Map && errors.isNotEmpty) {
        final firstError = errors.values.first;
        throw Exception(firstError is List ? firstError.first : firstError);
      }
      throw Exception(data["message"] ?? "Erreur de validation");
    }

    throw Exception("Erreur lors de l'enregistrement (${response.statusCode})");
  }

  static Future<Map<String, dynamic>> confirmerDepart(int id) async {
    final url = Uri.parse('$baseUrl/visiteur/$id/confirm-depart/');

    final response = await http.post(url, headers: headers);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    }

    try {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? "Erreur serveur inconnue");
    } catch (_) {
      throw Exception(
          "Erreur serveur (${response.statusCode}). Vérifiez les logs Django.");
    }
  }
}