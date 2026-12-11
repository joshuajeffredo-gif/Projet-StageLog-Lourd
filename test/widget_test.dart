import 'dart:convert';

import 'package:app_auth/api_service.dart';
import 'package:app_auth/pages/home.dart';
import 'package:app_auth/pages/login.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

/// Soumet le formulaire au clavier ou au bouton avec une API simulée.
Future<void> soumettreConnexion(
  WidgetTester tester,
  MockClient client, {
  bool avecClavier = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: LoginPage(apiService: ApiService(client: client)),
    ),
  );
  // Les espaces permettent de vérifier le traitement de chaque champ.
  await tester.enterText(find.byType(TextField).first, ' tuteur@stagelog.fr ');
  await tester.enterText(find.byType(TextField).last, ' mot de passe ');
  if (avecClavier) {
    await tester.testTextInput.receiveAction(TextInputAction.done);
  } else {
    await tester.tap(find.text('Se connecter'));
  }
  // Attend la réponse simulée et la fin des animations de l’interface.
  await tester.pumpAndSettle();
}

/// Vérifie les parcours de connexion StageLog du formulaire jusqu’au résultat.
void main() {
  testWidgets('affiche le rôle reçu de l’API sur l’accueil', (tester) async {
    // Contrôle la requête envoyée avant de simuler la réponse d’un compte valide.
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/login.php');
      expect(jsonDecode(request.body), {
        'email': 'tuteur@stagelog.fr',
        'password': ' mot de passe ',
      });
      return http.Response('{"authenticated":true,"role":"tuteur"}', 200);
    });

    await soumettreConnexion(tester, client, avecClavier: true);

    expect(find.text('Bienvenue tuteur'), findsOneWidget);
  });

  testWidgets('refuse des identifiants rejetés par l’API', (tester) async {
    final client = MockClient(
      (_) async => http.Response('{"authenticated":false}', 401),
    );

    await soumettreConnexion(tester, client);

    // Le refus laisse le formulaire affiché et bloque l’accès à l’accueil.
    expect(find.text('Identifiants incorrects.'), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
  });

  testWidgets('affiche l’indisponibilité du service', (tester) async {
    final client = MockClient(
      (_) async => http.Response('{"authenticated":false}', 503),
    );

    await soumettreConnexion(tester, client);

    // Après l’erreur, le bouton redevient disponible pour un nouvel essai.
    expect(find.text('Service de connexion indisponible.'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
  });
}
