<div align="center">

# Base Voltre V4

**Base de serveur FiveM premium — désormais open source.**

`ESX-based` · `v4.0.40` · `game build 3751`

</div>

---

## À propos

La **Base Voltre V4** était une base de serveur **GTA V / FiveM** vendue,
construite sur ESX. Après la fuite et la revente non autorisée de la base, elle
est publiée ici **en libre accès** afin qu'elle n'ait plus aucune valeur
marchande pour les revendeurs et les arnaqueurs.

> ⚠️ **Si on vous vend « la Base Voltre V4 », c'est une arnaque : elle est
> gratuite ici.**

Cette version est **autonome** : le système de licence propriétaire est
désactivé et **aucun appel vers une infrastructure externe** n'est effectué.

## Histoire de la base

Le développement de la Base Voltre a **commencé en 2022**. Au fil des années,
elle a évolué à travers plusieurs générations (**V1 → V2 → V3 → V4**), chacune
réécrivant et enrichissant le framework maison basé sur ESX.

<!-- TODO (à compléter par Voltre) : résumé du message d'explication du leak +
     chronologie précise des différentes fuites (dates, versions concernées). -->

La base a connu **plusieurs fuites** successives. Plutôt que de laisser des
tiers la revendre ou s'en servir pour arnaquer, Voltre a choisi de la rendre
**publique et gratuite** : une base diffusée librement n'a plus aucune valeur à
la revente.

## Prax Studio

Cette base est partagée par l'équipe derrière **Prax Studio**.

> 🌐 **Découvrez nos créations et nos offres FiveM sur
> [prax-studio.fr](https://prax-studio.fr)**

Pour des bases, scripts et serveurs sur mesure, du support et des projets
professionnels, c'est chez Prax Studio que ça se passe.

## Contenu

- `resources/[voltre]/voltre-core` — le cœur ESX de la base. Modules :
  administration, métiers (police, ambulance, mécano, immobilier, taxi,
  restaurants, fermes, concessions, WeazelNews, gouvernement…), illégal,
  gameplay, véhicules, monde, UI.
- `resources/[voltre]/voltre-ui` — interface NUI (inventaire, HUD, menus…).
- `resources/[voltre]/voltre-loader` — chargeur / bootstrap de la base.
- `resources/[voltre]/voltre-deps` — dépendances embarquées (ox_lib, oxmysql,
  pma-voice, PolyZone…). Voir [CREDITS.md](CREDITS.md).
- `resources/[voltre]/voltre-cache` — micro-service de cache d'images (code).
- `resources/[voltre]/voltre-image-maker` — génération des visuels
  (vêtements/véhicules/items).
- `resources/voltre-blur` — addon ReShade optionnel (flou en jeu, opt-in).

## Installation

> Nécessite **MySQL/MariaDB** et un serveur **FiveM/txAdmin** (build 3751+).

1. Clonez le dépôt dans le dossier `resources` de votre serveur :
   ```
   cd server-data/resources
   git clone <url-du-depot> [voltre-base]
   ```
2. Copiez la configuration d'exemple et renseignez vos valeurs :
   ```
   cp server.cfg.example server.cfg
   ```
   - `sv_licensekey` : votre clé Cfx.re (https://keymaster.fivem.net).
   - `mysql_connection_string` : vos identifiants MySQL.
3. Installez les dépendances Node et **buildez les UI** (non incluses dans le
   dépôt) :
   ```
   cd resources/[voltre]/voltre-core/modules/ui/web && npm install && npm run build
   ```
   Faites de même pour les autres ressources Node (`voltre-cache`,
   `voltre-image-maker`, `voltre-ui`) si besoin.
4. **Caches d'images** : non fournis (régénérables via `voltre-image-maker`).
   L'inventaire fonctionnera, mais certaines icônes seront absentes tant que le
   cache n'est pas généré.
5. Importez les migrations SQL présentes dans les ressources, puis démarrez le
   serveur.

## Licence et autonomie

- Le système de licence Voltre (`api.voltre.fr`, heartbeat, JWT de la NUI) est
  **désactivé** (`set voltre_offline_bypass "true"`).
- Les **webhooks Discord** et tous les appels réseau externes ont été
  **neutralisés** — aucune donnée ne quitte votre serveur.

## Ce qui a été retiré

Pour des raisons de droits d'auteur et de sécurité, certains éléments ne sont
pas inclus (apps lb-phone, code d'autres auteurs, contenu sous copyright, outil
d'injection, caches générés, secrets). Détails dans [CREDITS.md](CREDITS.md).

## Avertissement

Ce projet est fourni **tel quel**, sans garantie ni support. Il intègre des
composants tiers restant sous leurs licences respectives (voir
[CREDITS.md](CREDITS.md)). Vous êtes responsable du respect des conditions
d'utilisation de FiveM/Cfx.re et des droits des contenus que vous ajoutez.

Ce dépôt ne contient **aucun** contenu de Rockstar Games / Take-Two.

---

<div align="center">

**Proposé par [Prax Studio](https://prax-studio.fr) · [prax-studio.fr](https://prax-studio.fr)**

</div>
