import 'dart:convert';
import 'package:http/http.dart' as http;

class BilanService {
  // Mettre à true quand le server.js des camarades est démarré
  static const bool utiliserApiReelle = false;

  // Remplacer par l'IP de la VM si besoin (ex: http://192.168.1.45:3000/api)
  static const String baseUrl = 'http://localhost:3000/api';

  Future getBilanJury(int idEtudiant) async {
    if (utiliserApiReelle) {
      final response = await http.get(Uri.parse('$baseUrl/bilan-jury/$idEtudiant'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Erreur API : ${response.statusCode}');
      }
    }

    // Données de test locales (en attendant le server.js)
    await Future.delayed(const Duration(milliseconds: 500));
    return {
      'stage': {
        'id_stage': 1,
        'nom': 'Dupont',
        'prenom': 'Alex',
        'nom_entreprise': 'TechSolutions SARL',
        'adresse': '12 Rue de l\'Innovation, 75000 Paris',
        'date_debut': '2026-05-11',
        'date_fin': '2026-06-26',
      },
      'missions': [
        {
          'id_mission': 1,
          'titre': 'Développement de l\'API REST StageLog',
          'date_debut': '2026-05-12',
          'date_fin': '2026-05-22',
          'duree_minutes': 420,
          'technologies': 'Node.js, Express, MariaDB',
          'difficultes': 'Gestion des requêtes préparées et jointures SQL.',
          'solutions': 'Utilisation de mysql2/promise et tests sous phpMyAdmin.',
          'competences': [
            'Développer la présence en ligne de l\'organisation',
            'Mettre à disposition des utilisateurs un service informatique'
          ]
        },
        {
          'id_mission': 2,
          'titre': 'Création du module mobile Bilan Jury',
          'date_debut': '2026-05-25',
          'date_fin': '2026-06-05',
          'duree_minutes': 360,
          'technologies': 'Flutter, Dart, PDF',
          'difficultes': 'Mise en page du document PDF multi-pages.',
          'solutions': 'Utilisation du package pdf et affichage de synthèse à l\'écran.',
          'competences': [
            'Gérer le patrimoine informatique',
            'Travailler en mode projet'
          ]
        }
      ]
    };
  }
}