import '../core/config/app_config.dart';
import '../core/error/failure.dart';
import '../core/network/api_client.dart';

/// Appels à l'API Django des visiteurs (`/api/visiteur/...`).
///
/// Passe par [ApiClient] : clé `X-Terminal-Key`, délais, messages d'erreur
/// lisibles. Les erreurs remontent en [Failure] dont `toString()` est le
/// message à afficher tel quel.
class ApiService {
  ApiService._();

  static ApiClient? _instance;

  static ApiClient get _client => _instance ??= ApiClient(
        baseUrl: AppConfig.apiBaseUrl,
        terminalKey: AppConfig.terminalApiKey,
      );

  /// Pour les tests : remplace le client HTTP.
  static set client(ApiClient value) => _instance = value;

  static Future<Map<String, dynamic>> statistiques() async {
    final r = await _client.get('/visiteur/statistiques/');
    _check(r, 'Erreur lors du chargement des statistiques.');
    return r.data;
  }

  static Future<List<dynamic>> visiteursActifs() async {
    final r = await _client.get('/visiteur/actifs/');
    _check(r, 'Impossible de récupérer les visiteurs.');
    return r.data['results'] as List<dynamic>? ?? const [];
  }

  static Future<List<dynamic>> visiteursConfirmes() async {
    final r = await _client.get('/visiteur/confirmes/');
    _check(r, 'Impossible de récupérer les visites terminées.');
    return r.data['results'] as List<dynamic>? ?? const [];
  }

  /// Visiteur déjà connu pour ce numéro de pièce, ou null.
  static Future<Map<String, dynamic>?> rechercherCni(String cni) async {
    final r = await _client.get('/visiteur/by-cni/', query: {'num_cni': cni});
    _check(r, 'Erreur lors de la recherche de la pièce.');
    if (r.data['found'] == true) {
      return r.data['visiteur'] as Map<String, dynamic>?;
    }
    return null;
  }

  /// Visiteurs déjà venus dont le numéro de pièce commence par [debut]
  /// (au plus 8, un par numéro ; liste vide sous 3 caractères).
  static Future<List<Map<String, dynamic>>> rechercherCniParDebut(
      String debut) async {
    final r = await _client.get('/visiteur/search-cni/', query: {'q': debut});
    _check(r, 'Erreur lors de la recherche de la pièce.');
    final results = r.data['results'] as List<dynamic>? ?? const [];
    return results.whereType<Map<String, dynamic>>().toList();
  }

  static Future<Map<String, dynamic>> enregistrerVisiteur({
    required String nom,
    required String prenom,
    required String cni,
    required String telephone,
    required String motif,
    required int nbrVisiteur,
  }) async {
    final r = await _client.postJson('/visiteur/visitregister/', {
      'nom': nom,
      'prenom': prenom,
      'num_cni': cni,
      'telephone': telephone,
      'motif': motif,
      'nbr_visiteur': nbrVisiteur,
    });
    _check(r, "Erreur lors de l'enregistrement (${r.statusCode}).");
    return r.data;
  }

  static Future<Map<String, dynamic>> confirmerDepart(int id) async {
    final r = await _client.postJson('/visiteur/$id/confirm-depart/');
    _check(r, 'Erreur serveur (${r.statusCode}).');
    return r.data;
  }

  static void _check(ApiResponse r, String fallback) {
    if (!r.isSuccess) throw Failure(r.errorMessage(fallback));
  }
}
