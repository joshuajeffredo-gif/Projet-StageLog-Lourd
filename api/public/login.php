<?php

// Point d’entrée JSON de la connexion utilisée par le client Flutter.
declare(strict_types=1);

require_once __DIR__ . '/../src/auth.php';
require_once __DIR__ . '/../src/http.php';

/** Envoie la réponse JSON et termine le traitement de la requête. */
function repondre(int $statut, ?string $role = null): void
{
    http_response_code($statut);
    header('Content-Type: application/json; charset=utf-8');
    header('Cache-Control: no-store');
    // Le rôle figure dans la réponse uniquement après une connexion réussie.
    $reponse = ['authenticated' => $role !== null];
    if ($role !== null) {
        $reponse['role'] = $role;
    }
    echo json_encode($reponse);
    exit;
}

// La réponse CORS dépend de l’origine envoyée par le navigateur.
$methode = $_SERVER['REQUEST_METHOD'] ?? '';
$origineWeb = $_SERVER['HTTP_ORIGIN'] ?? null;
header('Vary: Origin');
if (accepteOrigineWeb($origineWeb)) {
    header('Access-Control-Allow-Origin: ' . $origineWeb);
    // Le navigateur vérifie la permission d’envoyer du JSON avant son POST.
    if ($methode === 'OPTIONS') {
        header('Access-Control-Allow-Methods: POST');
        header('Access-Control-Allow-Headers: Content-Type');
        http_response_code(204);
        exit;
    }
}

// Seule une requête POST peut soumettre les identifiants.
if ($methode !== 'POST') {
    header('Allow: POST');
    repondre(405);
}

// Lit au plus un octet de plus que la limite pour détecter un corps trop grand.
$corps = file_get_contents('php://input', false, null, 0, 8193);
if ($corps === false || strlen($corps) > 8192) {
    repondre(400);
}

// Vérifie que le JSON fournit deux chaînes non vides avant de consulter la base.
$donnees = json_decode($corps, true);
$email = $donnees['email'] ?? null;
$password = $donnees['password'] ?? null;
if (!is_string($email) || trim($email) === '' || !is_string($password) || $password === '') {
    repondre(400);
}

try {
    $verification = verifierConnexion(connecterBase(), trim($email), $password);
    $role = $verification['role'] ?? null;
    // Les différents motifs de refus donnent tous la même réponse au client.
    repondre($role === null ? 401 : 200, $role);
} catch (RuntimeException $exception) {
    // Le journal PHP reçoit le détail technique et le client reçoit un statut 503.
    error_log('StageLog : ' . $exception->getMessage());
    repondre(503);
}
