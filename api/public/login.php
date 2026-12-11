<?php

declare(strict_types=1);

require_once __DIR__ . '/../src/auth.php';
require_once __DIR__ . '/../src/http.php';

function repondre(int $statut, ?string $role = null): void
{
    http_response_code($statut);
    header('Content-Type: application/json; charset=utf-8');
    header('Cache-Control: no-store');
    $reponse = ['authenticated' => $role !== null];
    if ($role !== null) {
        $reponse['role'] = $role;
    }
    echo json_encode($reponse);
    exit;
}

$methode = $_SERVER['REQUEST_METHOD'] ?? '';
$origineWeb = $_SERVER['HTTP_ORIGIN'] ?? null;
header('Vary: Origin');
if (accepteOrigineWeb($origineWeb)) {
    header('Access-Control-Allow-Origin: ' . $origineWeb);
    if ($methode === 'OPTIONS') {
        header('Access-Control-Allow-Methods: POST');
        header('Access-Control-Allow-Headers: Content-Type');
        http_response_code(204);
        exit;
    }
}

if ($methode !== 'POST') {
    header('Allow: POST');
    repondre(405);
}

$corps = file_get_contents('php://input', false, null, 0, 8193);
if ($corps === false || strlen($corps) > 8192) {
    repondre(400);
}

$donnees = json_decode($corps, true);
$email = $donnees['email'] ?? null;
$password = $donnees['password'] ?? null;
if (!is_string($email) || trim($email) === '' || !is_string($password) || $password === '') {
    repondre(400);
}

try {
    $verification = verifierConnexion(connecterBase(), trim($email), $password);
    $role = $verification['role'] ?? null;
    repondre($role === null ? 401 : 200, $role);
} catch (RuntimeException $exception) {
    error_log('StageLog : ' . $exception->getMessage());
    repondre(503);
}
