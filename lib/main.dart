import 'package:material_ui/material_ui.dart';
import 'pages/login.dart';

/// Point d’entrée de StageLog. Lance le widget racine dans Flutter.
void main() {
  runApp(const MyApp());
}

/// Configure le thème commun et le premier écran de l’application.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Authentification',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
        ),
      ),
      // L’utilisateur passe par le formulaire de connexion au démarrage.
      home: const LoginPage(),
    );
  }
}
