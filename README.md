# Projet StageLog Application Lourd

Le client Flutter envoie les identifiants à l'API PHP, qui vérifie le compte
dans MariaDB. Après la connexion, l'écran d'accueil affiche le rôle du compte.

## Prérequis

- Flutter avec une version de Dart compatible avec `^3.14.0` dans [pubspec.yaml](pubspec.yaml).
- PHP avec l'extension `pdo_mysql` et PowerShell 7 pour les commandes ci-dessous.
- Une base MariaDB StageLog existante. Le compte SQL de l'API doit pouvoir lire
  les colonnes `email`, `mot_de_passe` et `role` de la table `utilisateur`.
- Pour développer et compiler sous Windows, installez la charge de travail
  **Développement Desktop en C++** dans Visual Studio Installer et vérifiez la
  configuration avec `flutter doctor`.
  [Configuration Windows de Flutter](https://docs.flutter.dev/platform-integration/windows/setup)

## Démarrage local

Exécutez les commandes depuis la racine du dépôt, où se trouve `pubspec.yaml`.

### Démarrer l'API PHP

Vérifiez que `php -m` affiche `pdo_mysql`. Si l'extension manque, utilisez
`php --ini` pour repérer le fichier de configuration et activez-y `pdo_mysql`.

Adaptez l'hôte et le compte SQL à votre installation, puis lancez l'API.
Le mot de passe demandé ici est celui du compte MariaDB utilisé par l'API.

```powershell
$env:DB_HOST = "127.0.0.1"
$env:DB_USER = "stagelog_app"
$env:DB_PASSWORD = Read-Host "Mot de passe MariaDB" -MaskInput
php -S 127.0.0.1:8001 -t api/public
```

Si PHP ne charge aucun `php.ini`, gardez les variables ci-dessus et remplacez
la commande de démarrage par celle-ci pour charger l'extension depuis le
dossier d'installation de PHP.

```powershell
$phpExt = Join-Path (Split-Path (Get-Command php.exe).Source -Parent) 'ext'
php -d "extension_dir=$phpExt" -d extension=pdo_mysql -S 127.0.0.1:8001 -t api/public
```

Le port MariaDB par défaut est `3306` et le nom de la base est `stagelog_db`.
Définissez `DB_PORT` ou `DB_NAME` avant de lancer PHP si nécessaire.

Ouvrez le [diagnostic de connexion](http://127.0.0.1:8001/test-connexion.php)
pour vérifier la connexion à MariaDB, les droits de lecture et les origines
locales prévues pour Chrome. Le formulaire **Vérifier mon compte StageLog**
indique si un refus vient de l'adresse e-mail, du rôle ou du mot de passe.

### Lancer le client Flutter

Laissez l'API en cours d'exécution. Dans un second terminal, installez les
dépendances et lancez l'application Windows.

```powershell
flutter pub get
flutter run -d windows
```

Pour lancer le client dans Chrome, utilisez l'origine autorisée par défaut en
développement local.

```powershell
flutter run -d chrome --web-hostname=127.0.0.1 --web-port=8080
```

Si vous changez l'adresse du client web, définissez `STAGELOG_WEB_ORIGIN` côté
PHP avec le protocole, l'hôte et le port affichés dans le navigateur, par
exemple `http://127.0.0.1:8081`. Relancez ensuite l'API.

Dans Flutter, connectez-vous avec un compte StageLog existant ayant le rôle
`admin`, `etudiant`, `tuteur` ou `enseignant`. Son mot de passe est vérifié à
partir du hash stocké dans la colonne `mot_de_passe`.

## Tests Flutter

```powershell
flutter test
```

Les tests simulent l'API pour vérifier une connexion réussie, un refus des
identifiants et une indisponibilité du service. Ils peuvent être lancés avec
l'API PHP et MariaDB arrêtées.

## API sur la VM

Configurez les variables MariaDB dans l'environnement du serveur PHP et
faites pointer la racine publique de l'API vers `api/public`. Les identifiants
MariaDB restent sur le serveur. Configurez HTTPS sur l'URL de connexion et
appliquez une limite de tentatives de connexion au niveau du serveur HTTP.
Le client accepte HTTP pour un serveur local sur la boucle locale.
[Recommandations OWASP sur l'authentification](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html)

Indiquez l'URL HTTPS complète de `login.php` au lancement du client.

```powershell
flutter run -d windows --dart-define=STAGELOG_LOGIN_URL=https://stagelog.exemple.fr/login.php
```

Pour un client web déployé, configurez aussi `STAGELOG_WEB_ORIGIN` côté PHP
avec l'origine du site Flutter, par exemple `https://app.stagelog.exemple.fr`.

## Compiler l'application Windows

Depuis la racine du dépôt, lancez `flutter build windows` pour conserver
l'adresse de l'API locale. Pour utiliser l'API sur la VM, remplacez l'adresse
d'exemple ci-dessous par l'URL HTTPS complète de la route de connexion. Cette
URL doit être accessible depuis le poste qui exécutera StageLog.

```powershell
flutter build windows --dart-define=STAGELOG_LOGIN_URL=https://stagelog.exemple.fr/login.php
```

L'adresse est intégrée à la compilation. Pour en changer, recompilez
l'application avec la nouvelle URL.

Sur Windows x64, l'exécutable est généré dans
`build/windows/x64/runner/Release/app_auth.exe`. Pour déplacer ou distribuer
l'application, copiez le dossier `Release` complet avec ses DLL et ses données.

### Erreur `Unable to find suitable Visual Studio toolchain`

1. Ouvrez **Visual Studio Installer** et cliquez sur **Modifier** à côté de
   votre installation de Visual Studio.
2. Installez la charge de travail **Développement Desktop en C++** avec ses
   composants recommandés, notamment MSVC, les outils CMake et le SDK Windows.
3. Si l'installateur le demande, redémarrez Windows. Exécutez `flutter doctor -v`
   pour vérifier la section **Visual Studio - develop Windows apps**, puis
   relancez la compilation.

## Documentation du projet

[Cahier des charges du module Synthèse et Exports](Partie_Flutter_Synthese-%26-Exports/CdC_Partie_Synthese_%26_Exports.md)
