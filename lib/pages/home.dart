import 'package:material_ui/material_ui.dart';

import 'login.dart';

/// Affiche le rôle du compte connecté et donne accès à la déconnexion.
class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.role});

  /// Rôle du compte renvoyé par l’API, affiché dans le message de bienvenue.
  final String role;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Accueil"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // Remplace l’accueil pour éviter d’y revenir avec le bouton Retour.
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Text('Bienvenue $role', style: const TextStyle(fontSize: 30)),
      ),
    );
  }
}
