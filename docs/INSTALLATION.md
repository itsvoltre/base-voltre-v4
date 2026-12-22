# Installer la Base Voltre V4

Ce guide part de zéro : un serveur FiveM vide, une base de données, et le zip de
la base. Comptez une vingtaine de minutes.

> **La base contient tout ce qu'il faut.** Le dossier `resources` de votre
> serveur ne doit contenir **que** ce qu'il y a dans le zip (`[voltre]` et
> l'addon facultatif `voltre-blur`). N'ajoutez aucune autre ressource, pas même
> celles que FiveM fournit par défaut.
> Le détail est à l'étape 3.

## Ce qu'il faut avant de commencer

- **Le serveur FiveM** (les « artifacts » FXServer), dans une version récente :
  [Windows](https://runtime.fivem.net/artifacts/fivem/build_server_windows/master/)
  ou [Linux](https://runtime.fivem.net/artifacts/fivem/build_proot_linux/master/).
  La base impose la version de jeu 3751 (`sv_enforceGameBuild`), que les
  artifacts récents gèrent.
- **Une base de données MariaDB 10.4 ou plus** (ou MySQL 8). En local, XAMPP ou
  MariaDB suffisent ; chez un hébergeur, elle est fournie.
- **Une clé de serveur Cfx.re**, gratuite, sur [portal.cfx.re](https://portal.cfx.re).

Node.js n'est **pas** nécessaire : les interfaces sont déjà compilées dans le zip.

## 1. Télécharger la base

Ouvrez la page [Releases](https://github.com/itsvoltre/base-voltre-v4/releases)
du dépôt, prenez la dernière version et téléchargez le fichier
`base-voltre-v4-vX.Y.Z.zip`.

> Ne prenez pas le bouton **Code › Download ZIP** : ce sont les sources, sans
> les interfaces compilées. Le serveur afficherait des écrans vides ou
> `Unable to load UI`.

## 2. Préparer le dossier du serveur

Organisez votre serveur ainsi :

```
MonServeur/
├── server/                  ← les artifacts FXServer (FXServer.exe, citizen/…)
└── server-data/             ← le contenu du zip de la base
    ├── resources/
    │   ├── [voltre]/        ← voltre-core, voltre-deps, voltre-loader…
    │   └── voltre-blur/     ← addon facultatif (flou en jeu), éteint par défaut
    ├── sql/
    │   └── voltre_v4.sql
    └── server.cfg.example
```

Gardez le nom `[voltre]`, crochets compris : le chemin final doit être
`resources/[voltre]/voltre-core`.

## 3. Aucune autre ressource dans le serveur

C'est l'erreur la plus fréquente. Le dossier `resources` ne doit contenir
**que** `[voltre]` (et `voltre-blur`, fourni avec la base).

**Ne copiez pas les ressources par défaut de FiveM** (le dossier
`cfx-server-data`, ou ce qu'installe la recette « CFX Default » de txAdmin) :
`[system]`, `[managers]`, `[gameplay]`, `[gamemodes]`, `[local]`…, et donc pas
`spawnmanager`, `sessionmanager`, `mapmanager`, `basic-gamemode`, `hardcap`,
`chat`, `rconlog`, `fivem-map-skater`, etc.

**N'ajoutez pas non plus de copie séparée** d'`ox_lib`, `oxmysql`, `pma-voice`,
`PolyZone`, `screenshot-basic`, `xsound`, `cron`, `httpmanager` ni d'un ESX
(`es_extended`…).

Pourquoi : `voltre-deps` contient déjà spawnmanager, sessionmanager, ox_lib,
oxmysql, pma-voice, PolyZone, screenshot-basic, xsound, cron et httpmanager, et
se déclare sous leurs noms. Le framework ESX est intégré à `voltre-core`, et le
chat utilise celui du serveur (`resources_useSystemChat`). Une deuxième copie
démarre en double : apparition ratée ou écran noir à la connexion, exports
introuvables, voix qui ne marche pas, double connexion à la base de données.

Si une ressource de vos anciens serveurs déclare `dependency 'ox_lib'` ou
`dependency 'oxmysql'`, elle fonctionnera avec la base sans rien ajouter.

## 4. Créer la base de données

1. Créez une base vide, par exemple `voltre_v4` (interclassement
   `utf8mb4_general_ci`).
2. Importez-y `sql/voltre_v4.sql` (phpMyAdmin › Importer, ou HeidiSQL). Il
   contient toutes les tables et les données de départ : objets, métiers,
   grades, véhicules.

Les autres fichiers `.sql` présents dans les ressources n'ont pas besoin d'être
importés.

## 5. Configurer `server.cfg`

Copiez `server.cfg.example` en `server.cfg`, dans `server-data`, puis
renseignez :

| Ligne | À mettre |
|---|---|
| `sv_licensekey` | votre clé Cfx.re |
| `set mysql_connection_string` | adresse, nom de la base, utilisateur et mot de passe MySQL, par exemple `server=127.0.0.1;database=voltre_v4;userid=root;password=` |
| `add_principal identifier.fivem:0000000 group.admin` | votre identifiant FiveM, pour être administrateur |

Facultatif : `serverName` (nom affiché), `hexcolor` (couleur d'accent des
interfaces), `serverCHAR` (lien direct vers votre logo).

Ne partagez jamais votre `server.cfg` rempli : il contient votre clé et le mot
de passe de la base.

## 6. Démarrer le serveur

**Avec txAdmin** (recommandé) :

1. Lancez `FXServer.exe` sans argument et ouvrez txAdmin dans le navigateur.
2. Lors de la création du serveur, choisissez **Existing Server Data**
   (données existantes) et indiquez le dossier `server-data`. Ne choisissez
   **pas** une recette (« Popular Recipes » ou « CFX Default ») : elles
   installent les ressources par défaut de l'étape 3.
3. Dans **Settings › FXServer**, mettez **OneSync** sur **On** : la base en a
   besoin.
4. Démarrez le serveur.

**Sans txAdmin**, depuis le dossier `server-data` :

```
..\server\FXServer.exe +set onesync on +exec server.cfg
```

## 7. Vérifier et se connecter

Dans la console du serveur, vous devez voir :

- `Server license key authentication succeeded`
- `Database server connection established!`
- `Started resource` pour **voltre-deps, voltre-loader, voltre-core,
  voltre-cache, voltre-image-maker et voltre-ui**, et aucune autre ressource.

Dans FiveM, appuyez sur **F8** et tapez `connect localhost:30120` (ou l'adresse
de votre serveur).

## Chez un hébergeur

Les étapes sont les mêmes :

- Envoyez le contenu du dossier `resources` du zip par FTP dans `resources`,
  après avoir **vidé** ce dossier des ressources installées d'office.
- Importez le SQL dans le phpMyAdmin de l'hébergeur.
- Reprenez dans `server.cfg` les identifiants MySQL qu'il vous donne.
- Activez OneSync dans son panneau ou dans txAdmin.

## Erreurs fréquentes

| Ce que vous voyez | Cause et solution |
|---|---|
| `Unable to load UI`, écrans vides, `Build ox_lib` | Base téléchargée par **Code › Download ZIP**, ou envoi FTP incomplet : reprenez le zip de la release et renvoyez `[voltre]` en entier |
| Écran noir ou personnage qui n'apparaît pas à la connexion | Une ressource par défaut (`spawnmanager`, `basic-gamemode`, `mapmanager`…) est encore dans `resources` : retirez-la (étape 3) |
| Erreurs d'ox_lib ou d'oxmysql au démarrage, voix muette, connexion à la base en double | Copie séparée d'ox_lib, oxmysql, pma-voice… : supprimez-la (étape 3) |
| `Unable to establish a connection to the database` | `mysql_connection_string` incorrect, ou base de données éteinte |
| `Table '…' doesn't exist` | `sql/voltre_v4.sql` n'a pas été importé dans la base indiquée dans `server.cfg` |
| `Cannot find module 'image-js'` | Fichiers de `voltre-cache` manquants : renvoyez `[voltre]` en entier |
| Objets sans image | Normal pour les véhicules et les vêtements : générez-les en jeu avec `voltre-image-maker`. Pour un objet, ajoutez `resources/[voltre]/voltre-cache/images/items/<nom>.webp` |

## Mettre à jour la base

1. Téléchargez le zip de la nouvelle release.
2. Arrêtez le serveur et remplacez le dossier `resources/[voltre]`.
3. Gardez votre `server.cfg`, les images que vous avez ajoutées dans
   `voltre-cache/images` et le dossier `voltre-core/cache` (données du serveur) :
   copiez-les de côté avant de remplacer.
4. Lisez les notes de la release : elles disent si un fichier SQL est à importer.
