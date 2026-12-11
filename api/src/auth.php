<?php

// Connexion à MariaDB et vérification des comptes pour l’API et le diagnostic.
declare(strict_types=1);

// Seuls ces rôles peuvent accéder à StageLog depuis ce formulaire.
const ROLES_AUTORISES = ['admin', 'etudiant', 'tuteur', 'enseignant'];

/** Ouvre une connexion PDO avec les paramètres du serveur PHP. */
function connecterBase(): PDO
{
    $host = getenv('DB_HOST') ?: 'localhost';
    $port = getenv('DB_PORT') ?: '3306';
    $database = getenv('DB_NAME') ?: 'stagelog_db';
    $user = getenv('DB_USER') ?: 'stagelog_app';
    // Le mot de passe du compte MariaDB est fourni par l’environnement.
    $password = getenv('DB_PASSWORD');
    if ($password === false) {
        throw new RuntimeException('Variable DB_PASSWORD manquante.');
    }

    // PDO remonte les erreurs SQL et utilise les requêtes préparées de MariaDB.
    return new PDO(
        "mysql:host=$host;port=$port;dbname=$database;charset=utf8mb4",
        $user,
        $password,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_EMULATE_PREPARES => false,
        ]
    );
}

/**
 * Vérifie le compte, son rôle et son mot de passe. Le statut sert au diagnostic.
 *
 * @return array{statut: string, role?: string}
 */
function verifierConnexion(
    PDO $pdo,
    string $email,
    string $password
): array {
    // Le paramètre de la requête transmet l’adresse comme une valeur SQL.
    $requete = $pdo->prepare(
        'SELECT mot_de_passe, role FROM utilisateur WHERE email = :email LIMIT 1'
    );
    $requete->execute(['email' => $email]);
    $compte = $requete->fetch(PDO::FETCH_ASSOC);

    // Vérifie un hash fictif si le compte manque pour réduire l’écart de durée.
    $hashFictif = '$2y$10$6Hi1UpeYRFYd.cek/iVPd.nc6yt597Cr0UPRASuf1CMfhjlq.sBQK';
    $motDePasseValide = password_verify($password, $compte['mot_de_passe'] ?? $hashFictif);

    // Le diagnostic distingue les motifs de refus à partir de ces statuts.
    if ($compte === false) {
        return ['statut' => 'compte_introuvable'];
    }

    if (!in_array($compte['role'], ROLES_AUTORISES, true)) {
        return ['statut' => 'role_non_autorise'];
    }

    if (!$motDePasseValide) {
        return ['statut' => 'mot_de_passe_incorrect'];
    }

    // Fournit le rôle uniquement quand toutes les vérifications ont réussi.
    return ['statut' => 'authentifie', 'role' => $compte['role']];
}
