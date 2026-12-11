import 'dart:convert';

import 'package:http/http.dart' as http;

/// Envoie les identifiants à l’API StageLog et lit le rôle du compte connecté.
class ApiService {
  /// Accepte un client HTTP de test et lit l’URL fournie par `--dart-define`.
  /// Sans configuration, utilise le serveur PHP local.
  const ApiService({
    this._client,
    this._loginUrl = const String.fromEnvironment(
      'STAGELOG_LOGIN_URL',
      defaultValue: 'http://127.0.0.1:8001/login.php',
    ),
  });

  final http.Client? _client;
  final String _loginUrl;

  /// Renvoie le rôle si le compte est accepté et `null` si l’API le refuse.
  /// Signale par une exception une panne ou une réponse invalide.
  Future<String?> connecter(String email, String password) async {
    // Vérifie l’adresse et le protocole avant d’y envoyer le mot de passe.
    final uri = Uri.tryParse(_loginUrl);
    if (uri == null || uri.host.isEmpty || !_utiliseTransportAutorise(uri)) {
      throw const FormatException('Adresse de connexion invalide.');
    }

    // Le client injecté permet aux tests de simuler la réponse du serveur.
    final post = _client?.post ?? http.post;
    final response = await post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'email': email, 'password': password}),
    ).timeout(const Duration(seconds: 10));

    // Un refus du compte permet à l’écran d’afficher un message distinct.
    if (response.statusCode == 401) {
      return null;
    }
    if (response.statusCode != 200) {
      throw http.ClientException('Service de connexion indisponible.', uri);
    }

    // Un statut 200 doit être accompagné d’une confirmation et d’un rôle.
    final data = jsonDecode(response.body);
    if (data is Map<String, dynamic> && data['authenticated'] == true) {
      final role = data['role'];
      if (role is String && role.isNotEmpty) {
        return role;
      }
    }
    throw const FormatException('Réponse de connexion invalide.');
  }

  /// Autorise HTTP uniquement sur la machine de développement.
  bool _utiliseTransportAutorise(Uri uri) {
    return uri.scheme == 'https' ||
        (uri.scheme == 'http' &&
            const {'localhost', '127.0.0.1', '::1'}.contains(uri.host));
  }
}
