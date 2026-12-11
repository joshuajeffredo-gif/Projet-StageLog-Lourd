import 'package:material_ui/material_ui.dart';

import 'login.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.role});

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
