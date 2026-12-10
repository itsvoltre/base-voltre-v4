# Base Voltre V4

Base de serveur FiveM (GTA V roleplay), construite sur ESX. Ancienne base
vendue, aujourd'hui publiée en libre accès.

ESX · v4.0.40 · game build 3751

## Aperçu

HUD et éditeur d'interface :

![HUD et éditeur d'interface](docs/images/hud.png)

Inventaire :

![Inventaire](docs/images/inventaire.png)

Système de laboratoires :

![Système de laboratoires](docs/images/labos.png)

## À propos

La Base Voltre V4 était une base FiveM vendue sous licence. Après sa fuite et sa
revente non autorisée, elle est publiée ici gratuitement : une base diffusée
librement n'a plus aucune valeur à la revente.

Cette version est autonome : le système de licence est désactivé et aucun appel
vers une infrastructure externe n'est effectué.

Si on vous vend « la Base Voltre V4 », c'est une arnaque : elle est gratuite
ici. C'est aussi la seule version propre et officielle (voir la section
backdoors).

## Histoire

La base existe, dans sa lignée, depuis 2021, enrichie au fil des générations
(V1 à V4) sur un framework maison basé sur ESX. Le projet Voltre a été arrêté,
puis la V4 a fuité — la troisième fuite de la base. Plutôt que de laisser des
tiers la revendre ou s'approprier ce travail, c'est la dernière version, propre
et gratuite, qui est publiée ici.

## Backdoors

La plupart des bases Voltre qui circulent via des leaks contiennent des
backdoors et enregistrent vos informations. Les backdoors FiveM récentes
peuvent sortir de la sandbox et accéder aux fichiers de la machine qui héberge
le serveur ; une centaine de serveurs seraient déjà compromis. C'est ainsi que
la V4 a fuité (code exécuté côté serveur sur une démo, injecté dans le cache
Lua, puis sorti de la sandbox).

Cette version ne contient aucune backdoor ni aucun lien vers une API.

Pour vérifier si vos propres ressources sont infectées, un outil gratuit est
disponible : https://github.com/itsvoltre/fivem-anti-backdoor

## Contenu

- `resources/[voltre]/voltre-core` — cœur ESX. Administration, métiers (police,
  ambulance, mécano, immobilier, taxi, restaurants, fermes, concessions,
  WeazelNews, gouvernement…), illégal, gameplay, véhicules, monde, UI.
- `resources/[voltre]/voltre-ui` — interface NUI (inventaire, HUD, menus…).
- `resources/[voltre]/voltre-loader` — chargeur de la base.
- `resources/[voltre]/voltre-deps` — dépendances embarquées (ox_lib, oxmysql,
  pma-voice, PolyZone…). Voir [CREDITS.md](CREDITS.md).
- `resources/[voltre]/voltre-cache` — micro-service de cache d'images.
- `resources/[voltre]/voltre-image-maker` — génération des visuels.
- `resources/voltre-blur` — addon ReShade optionnel (flou en jeu).

## Installation

Tout est déjà compilé (interfaces, ox_lib, oxmysql) : il n'y a **rien à builder**,
et Node n'est pas nécessaire. Il faut une base de données MariaDB (10.4 ou plus)
et un serveur FiveM/txAdmin récent, avec **OneSync activé** (réglages de txAdmin).

1. Téléchargez le dépôt (bouton **Code** puis **Download ZIP**, ou `git clone`).
2. Copiez le dossier `resources/[voltre]` dans le dossier `resources` de votre
   serveur. Gardez le nom `[voltre]`, crochets compris : le chemin final est
   `resources/[voltre]/voltre-core`.
3. Créez une base de données vide, puis importez-y `sql/voltre_v4.sql`
   (phpMyAdmin, HeidiSQL…). Il contient les tables et les données de départ
   (objets, métiers, grades, véhicules). Les autres fichiers `.sql` des
   ressources n'ont pas besoin d'être importés.
4. Copiez `server.cfg.example` en `server.cfg` à la racine de votre serveur (à
   côté du dossier `resources`) et renseignez :
   - `sv_licensekey` : votre clé Cfx.re (https://portal.cfx.re)
   - `mysql_connection_string` : l'adresse, le nom de la base, l'utilisateur et
     le mot de passe MySQL
5. Démarrez le serveur. La console doit afficher
   `Database server connection established!`.

Chez un hébergeur (ZAP-Hosting, etc.), les étapes sont les mêmes : envoyez
`[voltre]` par FTP, importez le SQL dans le phpMyAdmin de l'hébergeur, et
reprenez les identifiants MySQL qu'il vous donne.

### Images et logo

- **Logo et couleur** : `serverCHAR` (lien direct vers une image) et `hexcolor`
  dans `server.cfg`.
- **Images fournies** : armes, une partie des objets, boutique, tablettes et
  icônes d'interface. Un objet sans image affiche un carton.
- **Ajouter une image d'objet** : un fichier `.webp` au nom de l'objet dans
  `resources/[voltre]/voltre-cache/images/items/` (par exemple `bread.webp`).
- **Véhicules et vêtements** : non fournis, à générer en jeu avec
  `voltre-image-maker`.

### Erreurs fréquentes

| Message | Cause |
|---|---|
| `Unable to load UI. Build ox_lib` ou `No such export awaitConnection` | Version du dépôt d'avant le 10/12/2026, ou envoi FTP incomplet : reprenez le dossier `[voltre]` en entier |
| `Cannot find module 'image-js'` | Même cause |
| `Unable to establish a connection to the database` | `mysql_connection_string` incorrect, ou base de données éteinte |
| `Table '…' doesn't exist` | `sql/voltre_v4.sql` n'a pas été importé dans la bonne base |

### Modifier les interfaces

Seulement si vous changez leur code source (Node 22) :

```
cd "resources/[voltre]/voltre-core/modules/ui/web"
npm ci
npm run build
```

## Autonomie

- Le système de licence Voltre (`api.voltre.fr`, heartbeat, JWT de la NUI) est
  désactivé (`set voltre_offline_bypass "true"`).
- Les webhooks Discord et tous les appels réseau externes ont été neutralisés :
  aucune donnée ne quitte votre serveur.

## Ce qui a été retiré

Pour des raisons de droits d'auteur et de sécurité : apps lb-phone, code
d'autres auteurs, contenu sous copyright, outil d'injection, caches générés,
secrets. Détails dans [CREDITS.md](CREDITS.md).

## Avertissement

Projet fourni tel quel, sans garantie ni support. Il intègre des composants
tiers restant sous leurs licences respectives (voir [CREDITS.md](CREDITS.md)).
Vous êtes responsable du respect des conditions d'utilisation de FiveM/Cfx.re et
des droits des contenus que vous ajoutez. Ce dépôt ne contient aucun fichier du jeu ;
certaines images sont des captures en jeu. GTA V appartient à Rockstar Games /
Take-Two.

## Prax

La suite est Prax, un nouveau projet qui repart de zéro, 100 % légal, avec une
vraie structure. L'objectif reste d'aider la communauté FR FiveM, avec des
outils gratuits à venir : https://prax-studio.fr

## Licence

GPL-3.0. Voir [LICENSE](LICENSE).
