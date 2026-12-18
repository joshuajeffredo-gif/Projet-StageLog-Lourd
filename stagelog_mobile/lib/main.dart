import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:file_picker/file_picker.dart';
import 'services/export_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StageLog Mobile',
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final exportService = ExportService();

    return Scaffold(
      appBar: AppBar(title: const Text('Synthèse & Exports')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () async {
                // 1. Choisir un dossier correctement
                final String? selectedDirectory = await FilePicker.platform.getDirectoryPath();

                // 2. Exporter le CSV avec des arguments nommés
                await exportService.exportCsv(
                  idStage: 1,
                  dateDebut: DateTime(2026, 1, 1),
                  dateFin: DateTime(2026, 12, 31),
                  folderPath: selectedDirectory,
                );

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Export CSV sauvegardé avec succès !')),
                  );
                }
              },
              child: const Text('Exporter CSV'),
            ),
          ],
        ),
      ),
    );
  }
}