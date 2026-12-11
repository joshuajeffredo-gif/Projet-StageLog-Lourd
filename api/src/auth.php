<?php

declare(strict_types=1);

const ROLES_AUTORISES = ['admin', 'etudiant', 'tuteur', 'enseignant'];

function connecterBase(): PDO
{
    $host = getenv('DB_HOST') ?: 'localhost';
    $port = getenv('DB_PORT') ?: '3306';
    $database = getenv('DB_NAME') ?: 'stagelog_db';
    $user = getenv('DB_USER') ?: 'stagelog_app';
    $password = getenv('DB_PASSWORD');
    if ($password === false) {
        throw new RuntimeException('Variable DB_PASSWORD manquante.');
    }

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

/** @return array{statut: string, role?: string} */
function verifierConnexion(
    PDO $pdo,
    string $email,
    string $password
): array {
    $requete = $pdo->prepare(
        'SELECT mot_de_passe, role FROM utilisateur WHERE email = :email LIMIT 1'
    );
    $requete->execute(['email' => $email]);
    $compte = $requete->fetch(PDO::FETCH_ASSOC);

    // Vérifie aussi un hash bcrypt quand l'adresse est inconnue.
    $hashFictif = '$2y$10$6Hi1UpeYRFYd.cek/iVPd.nc6yt597Cr0UPRASuf1CMfhjlq.sBQK';
    $motDePasseValide = password_verify($password, $compte['mot_de_passe'] ?? $hashFictif);

    if ($compte === false) {
        return ['statut' => 'compte_introuvable'];
    }

    if (!in_array($compte['role'], ROLES_AUTORISES, true)) {
        return ['statut' => 'role_non_autorise'];
    }

    if (!$motDePasseValide) {
        return ['statut' => 'mot_de_passe_incorrect'];
    }

    return ['statut' => 'authentifie', 'role' => $compte['role']];
}
