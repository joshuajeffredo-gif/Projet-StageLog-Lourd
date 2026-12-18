# CAHIER DES CHARGES & DOCUMENT DE VISION
## Projet : StageLog — Module Mobile « Synthèse & Exports »
**Formation :** BTS SIO (Option SLAM) — AP SLAM2 <br>
**Groupe :** Groupe 3 <br>
**Auteurs :** FOUGEROUX Emma-Gabrielle, JEFFREDO Joshua, AWAIYE Jad <br>
**Date :** Décembre 2026

---

## Sommaire

- [1. Présentation générale du projet](#presentation-generale)
  - [1.1 Contexte](#contexte)
  - [1.2 Solution proposée](#solution-proposee)
- [2. Définitions des notions clés du projet](#notions-cles)
- [3. Périmètre du projet et identification des acteurs](#perimetre-et-acteurs)
  - [3.1 Identification des acteurs](#acteurs)
  - [3.2 Répartition fonctionnelle](#repartition-fonctionnelle)
- [4. Contraintes du projet](#contraintes)
  - [4.1 Contraintes techniques](#contraintes-techniques)
  - [4.2 Contraintes de sécurité et conformité](#contraintes-securite)
- [5. Architecture technique](#architecture-technique)
  - [5.1 Schéma d'architecture applicative](#schema-architecture)
- [6. Schémas de conception](#schemas-conception)
  - [6.1 Carte mentale des fonctionnalités](#carte-mentale)
  - [6.2 Diagramme des cas d'utilisation (UML)](#diagramme-uml)
  - [6.3 Modélisation de la base de données (MCD / MLD)](#schema-bdd)
  - [6.4 Diagramme de classes métiers](#schema-metiers)
- [7. Documentation des traitements et requêtes SQL](#documentation-sql)
  - [7.1 Page Authentification](#auth)
  - [7.2 Traitement 1 : Générer le bilan complet pour le jury (PDF)](#traitement-1)
  - [7.3 Traitement 2 : Exporter les activités au format CSV](#traitement-2)

---

## <a id="presentation-generale"></a>1. Présentation générale du projet

### <a id="contexte"></a>1.1 Contexte
Dans le cadre du suivi des stages de BTS SIO, les étudiants, tuteurs et enseignants ont besoin d'accéder rapidement aux synthèses d'activités et aux documents officiels de bilan, y compris en mobilité. Jusqu'à présent, la consultation des récapitulatifs et l'export des données nécessitaient un accès depuis un poste fixe ou l'application lourde de bureau.

### <a id="solution-proposee"></a>1.2 Solution proposée
Le module mobile **StageLog — Synthèse & Exports** est une application mobile développée sous Flutter connectée à distance à la base de données centralisée `stagelog_db` via une API REST (JavaScript / JSON). Elle permet à un utilisateur authentifié de consulter la synthèse d'un stage et de générer directement depuis son smartphone le **bilan complet pour le jury au format PDF ainsi que l'export CSV des activités**.

---

## <a id="notions-cles"></a>2. Définitions des notions clés du projet

- **Bilan complet pour le jury (Export PDF) :** Document récapitulatif officiel regroupant les informations générales du stage (étudiant, entreprise d'accueil, dates) ainsi que la liste chronologique des missions **validées par le tuteur** (`valide_par_tuteur = 1`) et les compétences BTS SIO associées.
- **Export CSV des activités :** Fichier tabulaire structuré (colonnes séparées par des points-virgules) listant les missions enregistrées sur un stage — avec possibilité de filtrer sur une période donnée — afin de permettre une exploitation directe dans un tableur.
- **API REST (Mode JS / JSON) :** Interface serveur intermédiaire développée en JavaScript (Node.js / Express) qui reçoit les requêtes HTTP de l'application mobile Flutter, exécute les requêtes SQL sur la base MariaDB distante et renvoie les résultats au format JSON.

---

## <a id="perimetre-et-acteurs"></a>3. Périmètre du projet et identification des acteurs

### <a id="acteurs"></a>3.1 Identification des acteurs
- **Utilisateur mobile (Étudiant, Tuteur ou Enseignant) :** S'authentifie sur l'application mobile pour consulter la synthèse d'un stage, générer le bilan PDF destiné au jury ou exporter les activités au format CSV.

### <a id="repartition-fonctionnelle"></a>3.2 Répartition fonctionnelle

#### Application Mobile (Flutter / Dart — API REST JS & MariaDB)
- **Cible :** Étudiants, Tuteurs en entreprise et Enseignants référents.
- **Justification :** Permettre la consultation immédiate des synthèses et la génération/partage de documents d'évaluation (PDF et CSV) en mobilité depuis un smartphone.
- **Périmètre fonctionnel (Module Synthèse & Exports) :**
  - **Authentification :** Connexion sécurisée via email et mot de passe (`utilisateur`).
  - **Traitement 1 — Génération du bilan complet pour le jury (PDF) :** Récupération des informations du stage, de l'entreprise et des missions validées par le tuteur (`valide_par_tuteur = 1`) avec leurs compétences, puis génération du fichier PDF.
  - **Traitement 2 — Export CSV des activités :** Extraction des missions d'un stage (avec filtrage optionnel par période de dates) et génération d'un fichier `.csv` exportable.

---

## <a id="contraintes"></a>4. Contraintes du projet

### <a id="contraintes-techniques"></a>4.1 Contraintes techniques
- **Base de données unique :** MariaDB (`stagelog_db`) hébergée sur serveur distant.
- **Technologies imposées :**
  - Client Mobile : Framework **Flutter** (langage Dart).
  - Couche d'accès aux données : **API REST en JavaScript** (Node.js / Express) échangeant des flux JSON via requêtes HTTP (`GET` / `POST`).
  - Requêtes SQL : Requêtes préparées sécurisées côté serveur API.
- **Environnement et versioning :** Dépôt Git hébergé sur GitHub.

### <a id="contraintes-securite"></a>4.2 Contraintes de sécurité et conformité
- **Authentification obligatoire :** Aucune synthèse ni export ne peut être généré sans authentification préalable de l'utilisateur (`<<include>>`).
- **Protection des accès et requêtes :** Utilisation systématique de requêtes paramétrées (`?`) côté API pour prévenir toute injection SQL.
- **Intégrité des bilans officiels :** Le bilan PDF destiné au jury n'intègre exclusivement que les missions ayant reçu la validation officielle du tuteur (`valide_par_tuteur = 1`).

---

## <a id="architecture-technique"></a>5. Architecture technique

### <a id="schema-architecture"></a>5.1 Schéma d'architecture applicative

![Schéma architecture](./Partie_Flutter_Synthese-&-Exports/Schema_architecture.png)

---

## <a id="schemas-conception"></a>6. Schémas de conception

### <a id="carte-mentale"></a>6.1 Carte mentale des fonctionnalités
![Carte mentale des fonctionnalités](./Partie_Flutter_Synthese-&-Exports/Carte_mentale_des_fonctionnalites_Synthese_&_Exports.png)

### <a id="diagramme-uml"></a>6.2 Diagramme des cas d'utilisation (UML)
![Diagramme des cas d'utilisation](./Partie_Flutter_Synthese-&-Exports/Diagramme_de_cas_d_utilisation_UML__Module_Synthese-&-Exports.png)

- Relations modélisées :
  - `<<include>>` : L'authentification est obligatoire avant d'exécuter la génération PDF ou l'export CSV.

### <a id="schema-bdd"></a>6.3 Modélisation de la base de données (MCD / MLD)
![BDD](./Partie_Flutter_Synthese-&-Exports/Schema_de_baseV3.png)

### <a id="schema-metiers"></a>6.4 Diagramme de classes métiers
![Diagramme de classes métiers](./Partie_Flutter_Synthese-&-Exports/Diagramme_de_classes_metiers_Modele_objet_Flutter-Dart.png)

---

## <a id="documentation-sql"></a>7. Documentation des traitements et requêtes SQL

### <a id="auth"></a>7.1 Page Authentification

* **Table impactée :** `utilisateur` (`SELECT`)
* **Requête SQL :**
```sql
SELECT id_utilisateur, nom, prenom, mot_de_passe, role
FROM utilisateur
WHERE email = ?;
```

### <a id="traitement-1"></a>7.2 Traitement 1 : Générer le bilan complet pour le jury (PDF)

* **Table impactée :** `stage`, `utilisateur`, `entreprise`, `mission`, `competence`, `mobiliser` (`SELECT`)
* **Requête SQL :**
![Page application Traitement 1](./Partie_Flutter_Synthese-&-Exports/Page_stagelog_mobile_1.png)
![Page application Traitement 1](./Partie_Flutter_Synthese-&-Exports/Page_stagelog_mobile_2.png)
![Page application Traitement 1](./Partie_Flutter_Synthese-&-Exports/Page_stagelog_mobile_3.png)

```sql
-- 1. Informations du stage, de l'étudiant et de l'entreprise
SELECT utilisateur.nom, utilisateur.prenom, entreprise.nom_entreprise, entreprise.adresse,
       stage.id_stage, stage.date_debut, stage.date_fin
FROM stage
INNER JOIN utilisateur ON stage.id_etudiant = utilisateur.id_utilisateur
INNER JOIN entreprise ON stage.id_entreprise = entreprise.id_entreprise
WHERE stage.id_etudiant = ?;

-- 2. Missions validées par le tuteur uniquement
SELECT id_mission, titre, date_debut, date_fin, duree_minutes, technologies, difficultes, solutions
FROM mission
WHERE id_stage = ? AND valide_par_tuteur = 1
ORDER BY date_debut ASC;

-- 3. Compétences associées à une mission validée
SELECT competence.nom_competence
FROM competence
INNER JOIN mobiliser ON competence.id_competence = mobiliser.id_competence
WHERE mobiliser.id_mission = ?;
```

### <a id="traitement-2"></a>7.3 Traitement 2 : Exporter les activités au format CSV

* **Table impactée :** `mission`, `stage` (`SELECT`)
* **Requête SQL :**
```sql
SELECT titre, date_debut, date_fin, duree_minutes, technologies, valide_par_tuteur
FROM mission
WHERE id_stage = ? 
  AND date_debut >= ? 
  AND date_fin <= ?
ORDER BY date_debut ASC;
```
