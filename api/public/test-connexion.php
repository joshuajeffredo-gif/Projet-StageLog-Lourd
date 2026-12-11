<?php

// Page de développement pour vérifier l’API, MariaDB et un compte StageLog.
declare(strict_types=1);

require_once __DIR__ . '/../src/http.php';

// Réserve le diagnostic au serveur PHP intégré et aux adresses locales.
$hote = $_SERVER['HTTP_HOST'] ?? '';
if (!serveurDeDeveloppementLocal() || !preg_match('/\A(?:127\.0\.0\.1|localhost|\[::1\])(?::\d+)?\z/', $hote)) {
    http_response_code(404);
    exit;
}

// Le formulaire doit être envoyé depuis la même origine que cette page.
$testCompte = ($_SERVER['REQUEST_METHOD'] ?? '') === 'POST';
if ($testCompte && ($_SERVER['HTTP_ORIGIN'] ?? '') !== 'http://' . $hote) {
    http_response_code(403);
    exit;
}

require_once __DIR__ . '/../src/auth.php';

// Désactive le cache et l’affichage dans un cadre.
// Le formulaire ne peut être envoyé qu’à cette origine.
header('Content-Type: text/html; charset=utf-8');
header('Cache-Control: no-store');
header("Content-Security-Policy: frame-ancestors 'none'; form-action 'self'");

// Prépare les résultats avant les vérifications qui dépendent de la base.
$originesChrome = array_filter(ORIGINES_FLUTTER_LOCALES, 'accepteOrigineWeb');
$connexion = 'À vérifier';
$detailConnexion = 'Activez l’extension pdo_mysql dans PHP.';
$lecture = 'En attente';
$detailLecture = 'La connexion à la base doit réussir avant ce test.';

// Vérifie le pilote et la configuration avant de tenter la connexion MariaDB.
if (class_exists(PDO::class) && in_array('mysql', PDO::getAvailableDrivers(), true)) {
    $detailConnexion = 'Renseignez DB_PASSWORD dans le terminal qui lance PHP.';
    if (getenv('DB_PASSWORD') !== false) {
        try {
            $pdo = connecterBase();
            $connexion = 'OK';
            $detailConnexion = 'L’API a ouvert une connexion à la base de données.';
        } catch (RuntimeException $exception) {
            error_log('Diagnostic StageLog — ' . $exception->getMessage());
            $detailConnexion = 'La connexion a échoué. Consultez le terminal PHP pour le détail.';
        }
    }
}

if (isset($pdo)) {
    try {
        // LIMIT 0 contrôle l’accès aux colonnes sans récupérer de compte.
        $pdo->query('SELECT email, mot_de_passe, role FROM utilisateur LIMIT 0');
        $lecture = 'OK';
        $detailLecture = 'L’API peut lire les colonnes utilisées pour la connexion.';
    } catch (PDOException $exception) {
        error_log('Diagnostic StageLog — ' . $exception->getMessage());
        $lecture = 'À vérifier';
        $detailLecture = 'Vérifiez la table utilisateur et les droits de lecture du compte SQL.';
    }
}

// Chaque résultat fournit un titre, un statut et un détail à afficher.
$resultats = [
    ['Serveur PHP', 'OK', 'L’API locale répond.'],
    ['Connexion à la base', $connexion, $detailConnexion],
    ['Lecture de la table utilisateur', $lecture, $detailLecture],
    ['Accès depuis Chrome', $originesChrome ? 'OK' : 'À vérifier', $originesChrome
        ? 'L’API autorise Flutter sur ' . implode(' ou ', $originesChrome) . '.'
        : 'Réglez STAGELOG_WEB_ORIGIN sur http://127.0.0.1:8080 avant de relancer PHP.'],
];

// Teste les identifiants soumis après avoir vérifié l’accès à la table.
$resultatCompte = null;
if ($testCompte && $lecture === 'OK') {
    $email = $_POST['email'] ?? '';
    $password = $_POST['password'] ?? '';
    if (!is_string($email) || trim($email) === '' || !is_string($password) || $password === '') {
        $resultatCompte = 'Renseigne ton adresse e-mail et ton mot de passe StageLog.';
    } else {
        try {
            $verification = verifierConnexion($pdo, trim($email), $password);
            // Traduit les statuts de l’API en messages pour le diagnostic local.
            $messages = [
                'compte_introuvable' => 'Aucun compte ne correspond à cette adresse dans la table utilisateur.',
                'role_non_autorise' => 'Compte trouvé. Les rôles acceptés sont ' . implode(', ', ROLES_AUTORISES) . '.',
                'mot_de_passe_incorrect' => 'Compte trouvé. Le mot de passe saisi ne correspond pas au hash enregistré.',
                'authentifie' => 'L’adresse, le rôle et le mot de passe ont été vérifiés. Tu peux te connecter dans Flutter.',
            ];
            $resultatCompte = $messages[$verification['statut']];
        } catch (RuntimeException $exception) {
            error_log('Diagnostic StageLog — ' . $exception->getMessage());
            $resultatCompte = 'La vérification a échoué. Consulte le terminal PHP pour le détail.';
        }
    }
}
?>
<!doctype html>
<html lang="fr">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Diagnostic de connexion — StageLog</title>
    <style>
        body { font: 1rem/1.5 system-ui, sans-serif; background: #f3f5fa; color: #17213d; margin: 0; }
        main { max-width: 46rem; margin: 3rem auto; padding: 0 1.25rem; }
        h1 { font-size: 1.75rem; }
        article { background: white; border: 1px solid #dce1ed; border-radius: .75rem; padding: 1rem 1.25rem; margin: .75rem 0; }
        h2 { font-size: 1.05rem; margin: 0; display: flex; flex-wrap: wrap; gap: .75rem; justify-content: space-between; align-items: center; }
        p { margin: .35rem 0 0; }
        .statut { padding: .15rem .65rem; border-radius: 1rem; font-size: .875rem; background: #fff1d2; color: #664500; }
        .ok { background: #dff3e9; color: #14583e; }
        form { display: grid; gap: .75rem; margin-top: .75rem; }
        label { display: grid; gap: .25rem; }
        input, button { font: inherit; border-radius: .4rem; padding: .45rem .65rem; }
        input { border: 1px solid #aeb8d0; width: 100%; box-sizing: border-box; }
        button { justify-self: start; color: white; background: #283c9d; border: 0; cursor: pointer; }
        #resultat-compte { margin: .75rem 0 0; font-weight: 600; }
        a { display: inline-block; margin-top: 1rem; color: #283c9d; }
    </style>
</head>
<body>
    <main>
        <h1>Diagnostic de connexion StageLog</h1>
        <?php
        // Affiche chaque résultat en échappant le texte inséré dans le HTML.
        foreach ($resultats as [$nom, $statut, $detail]): ?>
            <article>
                <h2>
                    <?= htmlspecialchars($nom, ENT_QUOTES, 'UTF-8') ?>
                    <span class="statut<?= $statut === 'OK' ? ' ok' : '' ?>">
                        <?= htmlspecialchars($statut, ENT_QUOTES, 'UTF-8') ?>
                    </span>
                </h2>
                <p><?= htmlspecialchars($detail, ENT_QUOTES, 'UTF-8') ?></p>
            </article>
        <?php endforeach; ?>
        <?php
        // Propose le formulaire uniquement si les colonnes sont accessibles.
        if ($lecture === 'OK'): ?>
            <article>
                <h2>Vérifier mon compte StageLog</h2>
                <?php if ($resultatCompte !== null): ?>
                    <p id="resultat-compte"><?= htmlspecialchars($resultatCompte, ENT_QUOTES, 'UTF-8') ?></p>
                <?php endif; ?>
                <form method="post" action="test-connexion.php">
                    <label>
                        Adresse e-mail StageLog
                        <input type="email" name="email" autocomplete="username" required>
                    </label>
                    <label>
                        Mot de passe StageLog
                        <input type="password" name="password" autocomplete="current-password" required>
                    </label>
                    <button type="submit">Vérifier le compte</button>
                </form>
            </article>
        <?php endif; ?>
        <a href="test-connexion.php">Relancer le diagnostic</a>
    </main>
</body>
</html>
