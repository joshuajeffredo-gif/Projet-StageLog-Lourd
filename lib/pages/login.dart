import 'package:material_ui/material_ui.dart';

import '../api_service.dart';
import 'home.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.apiService = const ApiService()});

  final ApiService apiService;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool masquerMotDePasse = true;
  bool connexionEnCours = false;

  Future<void> connexion() async {
    if (connexionEnCours) return;

    final email = emailController.text.trim();
    final password = passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      afficherErreur('Renseignez votre e-mail et votre mot de passe.');
      return;
    }

    setState(() => connexionEnCours = true);
    try {
      final role = await widget.apiService.connecter(email, password);
      if (!mounted) return;

      if (role == null) {
        afficherErreur('Identifiants incorrects.');
        return;
      }

      passwordController.clear();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => HomePage(role: role)),
      );
    } on Exception {
      if (mounted) afficherErreur('Service de connexion indisponible.');
    } finally {
      if (mounted) setState(() => connexionEnCours = false);
    }
  }

  void afficherErreur(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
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

              // Champ email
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

              // Champ mot de passe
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
                      setState(() {
                        masquerMotDePasse = !masquerMotDePasse;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // Bouton connexion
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
