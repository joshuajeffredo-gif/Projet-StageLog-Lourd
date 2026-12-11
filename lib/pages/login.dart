import 'package:material_ui/material_ui.dart';

import '../api_service.dart';
import 'home.dart';

/// Formulaire de connexion qui ouvre l’accueil quand l’API accepte le compte.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.apiService = const ApiService()});

  /// Service de connexion que les tests peuvent remplacer lors de la création.
  final ApiService apiService;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

/// Conserve la saisie et l’état quand Flutter reconstruit le formulaire.
class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool masquerMotDePasse = true;
  bool connexionEnCours = false;

  /// Valide le formulaire, appelle l’API et affiche le résultat à l’utilisateur.
  Future<void> connexion() async {
    // Le clavier peut soumettre le formulaire même quand le bouton est désactivé.
    if (connexionEnCours) return;

    // Retire les espaces autour de l’e-mail et conserve le mot de passe saisi.
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      afficherErreur('Renseignez votre e-mail et votre mot de passe.');
      return;
    }

    // L’état désactive le bouton et affiche la progression pendant la requête.
    setState(() => connexionEnCours = true);
    try {
      final role = await widget.apiService.connecter(email, password);
      // L’écran peut avoir été retiré pendant l’attente de la réponse.
      if (!mounted) return;

      if (role == null) {
        afficherErreur('Identifiants incorrects.');
        return;
      }

      // Efface le mot de passe et retire le formulaire de l’historique.
      passwordController.clear();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => HomePage(role: role)),
      );
    } on Exception {
      if (mounted) afficherErreur('Service de connexion indisponible.');
    } finally {
      // Réactive le bouton si le formulaire est encore affiché.
      if (mounted) setState(() => connexionEnCours = false);
    }
  }

  /// Affiche le dernier message d’erreur dans une barre temporaire.
  void afficherErreur(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
  }

  @override
  void dispose() {
    // Libère les contrôleurs quand Flutter retire le formulaire.
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        // Garde les champs accessibles quand le clavier réduit la hauteur.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock, size: 80, color: Colors.indigo),

              const SizedBox(height: 20),

              const Text(
                "Connexion",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),

              const Text("Connectez-vous à votre compte"),

              const SizedBox(height: 30),

              // Affiche le clavier adapté à la saisie d’une adresse e-mail.
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: "Adresse e-mail",
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              // Masque le mot de passe par défaut et autorise l’envoi au clavier.
              TextField(
                controller: passwordController,
                obscureText: masquerMotDePasse,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => connexion(),
                decoration: InputDecoration(
                  labelText: "Mot de passe",
                  prefixIcon: const Icon(Icons.lock),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      masquerMotDePasse
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      // Change la visibilité du texte saisi.
                      setState(() {
                        masquerMotDePasse = !masquerMotDePasse;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // Le libellé et l’état du bouton suivent la requête en cours.
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: connexionEnCours ? null : connexion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    connexionEnCours ? 'Connexion en cours…' : 'Se connecter',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
