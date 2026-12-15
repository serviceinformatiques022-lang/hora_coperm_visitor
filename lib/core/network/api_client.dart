import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../error/failure.dart';

/// Réponse brute du serveur : code HTTP et corps JSON décodé.
class ApiResponse {
  final int statusCode;
  final Map<String, dynamic> data;

  const ApiResponse(this.statusCode, this.data);

  bool get isSuccess => statusCode >= 200 && statusCode < 300;

  /// Message d'erreur renvoyé par le serveur, ou [fallback].
  ///
  /// Lit, dans l'ordre, les formats utilisés par l'API Django :
  /// `error`, `erreur`, `message`, `detail`, puis `errors` (validation DRF).
  String errorMessage(String fallback) {
    for (final key in const ['error', 'erreur', 'message', 'detail']) {
      final value = data[key];
      if (value != null && value.toString().isNotEmpty) return value.toString();
    }
    final errors = data['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      return (first is List && first.isNotEmpty ? first.first : first).toString();
    }
    if (statusCode == 403) {
      return "Terminal non autorisé : vérifiez TERMINAL_API_KEY dans .env.";
    }
    return fallback;
  }
}

/// Client HTTP partagé par tous les appels à l'API.
///
/// Repris de l'app de pointage HORA - COPERM : mêmes en-têtes, mêmes délais,
/// erreurs réseau converties en [Failure] avec un message lisible.
class ApiClient {
  final String baseUrl;
  final http.Client _client;
  final Map<String, String> _defaultHeaders;

  /// [terminalKey] est envoyée dans l'en-tête `X-Terminal-Key` : le serveur
  /// refuse (403) les actions des terminaux sans clé valide.
  ApiClient({required this.baseUrl, String? terminalKey, http.Client? client})
      : _client = client ?? http.Client(),
        _defaultHeaders = {
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
          if (terminalKey != null && terminalKey.isNotEmpty)
            'X-Terminal-Key': terminalKey,
        };

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$baseUrl$path').replace(queryParameters: query);

  Future<ApiResponse> get(
    String path, {
    Map<String, String>? query,
    Duration timeout = const Duration(seconds: 20),
  }) {
    return _guard(() => _client
        .get(_uri(path, query), headers: _defaultHeaders)
        .timeout(timeout));
  }

  Future<ApiResponse> postJson(
    String path, [
    Map<String, dynamic>? body,
    Duration timeout = const Duration(seconds: 15),
  ]) {
    return _guard(() => _client
        .post(
          _uri(path),
          headers: {..._defaultHeaders, 'Content-Type': 'application/json'},
          body: body == null ? null : jsonEncode(body),
        )
        .timeout(timeout));
  }

  Future<ApiResponse> _guard(Future<http.Response> Function() call) async {
    try {
      final response = await call();
      debugPrint(
          '[ApiClient] ${response.request?.url} -> ${response.statusCode}');
      // bodyBytes + utf8 : DRF n'indique pas toujours le charset, et `body`
      // retomberait alors en latin-1 (accents cassés).
      return ApiResponse(response.statusCode, _decode(response.bodyBytes));
    } on TimeoutException {
      throw const Failure('Délai dépassé. Vérifiez votre connexion.');
    } on SocketException {
      throw const Failure('Impossible de joindre le serveur.');
    } on http.ClientException catch (e) {
      throw Failure('Erreur réseau : ${e.message}');
    }
  }

  Map<String, dynamic> _decode(List<int> bytes) {
    if (bytes.isEmpty) return {};
    try {
      final decoded = jsonDecode(utf8.decode(bytes, allowMalformed: true));
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (e) {
      debugPrint('[ApiClient] réponse non JSON : $e');
    }
    return {};
  }
}
