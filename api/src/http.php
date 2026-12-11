<?php

// Règles d’accès HTTP partagées par l’API et la page de diagnostic.
declare(strict_types=1);

// Adresses utilisées par Flutter Web lors des essais sur la même machine.
const ORIGINES_FLUTTER_LOCALES = ['http://127.0.0.1:8080', 'http://localhost:8080'];

/** Vérifie que le serveur intégré à PHP reçoit une requête de la machine locale. */
function serveurDeDeveloppementLocal(): bool
{
    return PHP_SAPI === 'cli-server'
        && in_array($_SERVER['REMOTE_ADDR'] ?? '', ['127.0.0.1', '::1'], true);
}

/** Détermine si l’API peut autoriser l’origine du navigateur via CORS. */
function accepteOrigineWeb(?string $origine): bool
{
    // Une origine configurée remplace la liste prévue pour les essais locaux.
    $origineConfiguree = getenv('STAGELOG_WEB_ORIGIN');
    if ($origineConfiguree !== false) {
        return $origine === $origineConfiguree;
    }

    return serveurDeDeveloppementLocal() && in_array($origine, ORIGINES_FLUTTER_LOCALES, true);
}
