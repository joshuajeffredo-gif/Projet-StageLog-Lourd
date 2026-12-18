class Mission {
  final int idMission;
  final String titre;
  final DateTime dateDebut;
  final DateTime dateFin;
  final int dureeMinutes;
  final String technologies;
  final String difficultes;
  final String solutions;
  final int valideParTuteur;

  Mission({
    required this.idMission,
    required this.titre,
    required this.dateDebut,
    required this.dateFin,
    required this.dureeMinutes,
    required this.technologies,
    required this.difficultes,
    required this.solutions,
    required this.valideParTuteur,
  });

  factory Mission.fromJson(Map<String, dynamic> json) {
    return Mission(
      idMission: json['id_mission'],
      titre: json['titre'],
      dateDebut: DateTime.parse(json['date_debut']),
      dateFin: DateTime.parse(json['date_fin']),
      dureeMinutes: json['duree_minutes'],
      technologies: json['technologies'],
      difficultes: json['difficultes'],
      solutions: json['solutions'],
      valideParTuteur: json['valide_par_tuteur'],
    );
  }
}
