# Projet StageLog Application Lourd

L'écran de connexion appelle une API PHP qui vérifie le compte dans la table
`utilisateur` de la base MariaDB `stagelog_db`. Utilisez l'adresse et le mot de
passe d'un compte déjà présent avec le rôle `admin`, `etudiant`, `tuteur` ou
`enseignant`. La colonne `mot_de_passe`
contient un hash compatible avec [`password_verify`](https://www.php.net/manual/fr/function.password-verify.php).

## Démarrage local sous Windows

Dans un terminal PowerShell 7 ouvert dans `AppliLourde/app_auth`, démarrez l'API
avec PHP et l'extension [`pdo_mysql`](https://www.php.net/manual/fr/ref.pdo-mysql.php).
Adaptez l'hôte et le compte MariaDB à votre installation. Ce compte a besoin du
droit de lecture sur la table `utilisateur`.

```powershell
$env:DB_HOST = "127.0.0.1"
$env:DB_USER = "stagelog_app"
$env:DB_PASSWORD = Read-Host "Mot de passe MariaDB" -MaskInput
php -S 127.0.0.1:8001 -t api/public
```

Si `php -m` n'affiche pas `pdo_mysql`, activez l'extension dans `php.ini`.
Avec le PHP installé dans `D:\Logiciels\php`, cette commande la charge pour le test local.

```powershell
php -d 'extension_dir=D:\Logiciels\php\ext' -d extension=pdo_mysql -S 127.0.0.1:8001 -t api/public
```

Le port MariaDB par défaut est `3306` et le nom de la base est `stagelog_db`.
Si votre base utilise d'autres valeurs, renseignez `DB_PORT` ou `DB_NAME`
avant de démarrer PHP.

Dans un second terminal, lancez le client Flutter.

```powershell
flutter run -d windows
```

## Tester dans Chrome

Avec l'API PHP déjà démarrée, lancez Chrome depuis le terminal Flutter.
Le serveur PHP de développement autorise cette adresse locale par défaut.

```powershell
flutter run -d chrome --web-hostname=127.0.0.1 --web-port=8080
```

Ouvrez le [diagnostic de connexion](http://127.0.0.1:8001/test-connexion.php)
pour vérifier la connexion SQL, les droits de lecture et l'accès depuis Chrome.
Le formulaire local **Vérifier mon compte StageLog** indique si le refus vient
de l'adresse e-mail, du rôle ou du mot de passe.
Si vous changez l'adresse de Flutter, configurez l'origine correspondante dans
`STAGELOG_WEB_ORIGIN` dans le terminal de l'API avant de relancer PHP.

Pour compiler l'exécutable Windows, ajoutez la charge de travail
**Développement Desktop en C++** dans Visual Studio Installer, avec les
composants indiqués par `flutter doctor`.
[Configuration Windows de Flutter](https://docs.flutter.dev/platform-integration/windows/setup)

## API sur la VM

Configurez les variables MariaDB dans l'environnement du serveur PHP et
faites pointer la racine publique de l'API vers `api/public`. Les identifiants
MariaDB restent sur le serveur. Configurez HTTPS sur l'URL de connexion et
appliquez une limite de tentatives de connexion au niveau du serveur HTTP.
Le client accepte HTTP pour un serveur local sur la boucle locale.
[Recommandations OWASP sur l'authentification](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html)

Indiquez l'URL HTTPS complète de `login.php` au lancement du client.

```powershell
flutter run -d windows --dart-define=STAGELOG_LOGIN_URL=https://stagelog.exemple.fr/api/login.php
```
