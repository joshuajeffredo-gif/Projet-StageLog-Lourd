import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:path_provider/path_provider.dart';

class ExportService {
  final String baseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000';

  /// Exporte les activités d'un stage au format CSV.
  ///
  /// [idStage] : identifiant du stage concerné (obligatoire).
  /// [dateDebut] : date de début optionnelle pour filtrer les missions.
  /// [dateFin] : date de fin optionnelle pour filtrer les missions.
  /// [folderPath] : chemin absolu du dossier de destination (optionnel).
  ///                Si null, le fichier est sauvegardé dans le répertoire Documents de l'application.
  Future<void> exportCsv({
    required int idStage,
    DateTime? dateDebut,
    DateTime? dateFin,
    String? folderPath,
  }) async {
    try {
      // ---------------------------------------------------------------------
      // 1. Construction de l'URL d'appel API avec les paramètres de requête
      // ---------------------------------------------------------------------
      final uri = Uri.parse('$baseUrl/api/activites/export-csv')
          .replace(queryParameters: {
        'idStage': idStage.toString(),
        if (dateDebut != null) 'dateDebut': dateDebut.toIso8601String(),
        if (dateFin != null) 'dateFin': dateFin.toIso8601String(),
      });

      // ---------------------------------------------------------------------
      // 2. Appel HTTP GET vers l'API REST
      // ---------------------------------------------------------------------
      final response = await http.get(uri);

      if (response.statusCode != 200) {
        throw Exception(
          'Échec de l\'export CSV : ${response.statusCode} - ${response.body}',
        );
      }

      // Le corps de la réponse est le fichier CSV brut (encodage UTF-8).
      final csvContent = response.body;

      // ---------------------------------------------------------------------
      // 3. Sauvegarde du fichier CSV
      // ---------------------------------------------------------------------
      String filePath;
      if (folderPath != null && folderPath.isNotEmpty) {
        // Cas 1 : Le dossier est spécifié par l'utilisateur
        filePath = '$folderPath/activites_stage_$idStage.csv';
      } else {
        // Cas 2 : Le dossier n'est pas spécifié, on utilise le répertoire Documents
        final directory = await getApplicationDocumentsDirectory();
        filePath = '${directory.path}/activites_stage_$idStage.csv';
      }

      final file = File(filePath);
      await file.writeAsString(csvContent, encoding: utf8);

      // Confirmation dans la console (pour le débogage)
      print('CSV sauvegardé à : $filePath');

    } on SocketException {
      throw Exception(
        'Impossible de joindre l\'API. Vérifiez que le serveur Node.js est démarré et que l\'adresse $baseUrl est accessible.',
      );
    } catch (e) {
      throw Exception('Erreur lors de l\'export CSV : $e');
    }
  }
}
