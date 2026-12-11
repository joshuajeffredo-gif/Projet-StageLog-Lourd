import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  const ApiService({
    this._client,
    this._loginUrl = const String.fromEnvironment(
      'STAGELOG_LOGIN_URL',
      defaultValue: 'http://127.0.0.1:8001/login.php',
    ),
  });

  final http.Client? _client;
  final String _loginUrl;

  Future<String?> connecter(String email, String password) async {
    final uri = Uri.tryParse(_loginUrl);
    if (uri == null || uri.host.isEmpty || !_utiliseTransportAutorise(uri)) {
      throw const FormatException('Adresse de connexion invalide.');
    }

    final post = _client?.post ?? http.post;
    final response = await post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'email': email, 'password': password}),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 401) {
      return null;
    }
    if (response.statusCode != 200) {
      throw http.ClientException('Service de connexion indisponible.', uri);
    }

    final data = jsonDecode(response.body);
    if (data is Map<String, dynamic> && data['authenticated'] == true) {
      final role = data['role'];
      if (role is String && role.isNotEmpty) {
        return role;
      }
    }
    throw const FormatException('Réponse de connexion invalide.');
  }

  bool _utiliseTransportAutorise(Uri uri) {
    return uri.scheme == 'https' ||
        (uri.scheme == 'http' &&
            const {'localhost', '127.0.0.1', '::1'}.contains(uri.host));
  }
}
