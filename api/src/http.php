<?php

declare(strict_types=1);

const ORIGINES_FLUTTER_LOCALES = ['http://127.0.0.1:8080', 'http://localhost:8080'];

function serveurDeDeveloppementLocal(): bool
{
    return PHP_SAPI === 'cli-server'
        && in_array($_SERVER['REMOTE_ADDR'] ?? '', ['127.0.0.1', '::1'], true);
}

function accepteOrigineWeb(?string $origine): bool
{
    $origineConfiguree = getenv('STAGELOG_WEB_ORIGIN');
    if ($origineConfiguree !== false) {
        return $origine === $origineConfiguree;
    }

    return serveurDeDeveloppementLocal() && in_array($origine, ORIGINES_FLUTTER_LOCALES, true);
}
