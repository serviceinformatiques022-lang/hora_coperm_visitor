import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Configuration du terminal d'accueil (visiteurs).
///
/// Même mécanisme que l'app de pointage HORA - COPERM : les valeurs viennent
/// du fichier `.env` (voir `.env.example`), chargé dans `main()` avant
/// le lancement de l'app.
class AppConfig {
  AppConfig._();

  static const String envFile = '.env';

  /// Clés obligatoires du fichier `.env`.
  static const List<String> requiredKeys = ['API_BASE_URL', 'TERMINAL_API_KEY'];

  /// Racine de l'API, sans « / » final (ex. `http://192.168.1.10:8000/api`).
  static String get apiBaseUrl {
    final url = _require('API_BASE_URL');
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  /// Clé d'API du terminal, envoyée dans l'en-tête `X-Terminal-Key`.
  /// Doit figurer dans `POINTAGE_API_KEYS` côté serveur, sinon : 403.
  static String get terminalApiKey => _require('TERMINAL_API_KEY');

  static String get appName =>
      dotenv.maybeGet('APP_NAME') ?? 'PAC-CI · Visiteurs';

  /// Charge `.env` et vérifie que toutes les clés obligatoires sont présentes.
  static Future<void> load() async {
    await dotenv.load(fileName: envFile);
    final missing =
        requiredKeys.where((k) => (dotenv.maybeGet(k) ?? '').isEmpty).toList();
    if (missing.isNotEmpty) {
      throw StateError('Clés manquantes dans $envFile : ${missing.join(', ')}');
    }
  }

  static String _require(String key) {
    final value = dotenv.maybeGet(key);
    if (value == null || value.isEmpty) {
      throw StateError('La clé $key est absente du fichier $envFile.');
    }
    return value;
  }
}
