# Crédits & composants tiers

La **Base Voltre V4** est développée par **Voltre**. Elle s'appuie sur des
ressources open source tierces, redistribuées ici sous leurs licences
respectives (voir chaque dossier) :

| Composant | Dossier | Auteur / Projet | Licence |
|---|---|---|---|
| ox_lib | `resources/[voltre]/voltre-deps/modules/ox_lib` | Overextended | LGPL-3.0 |
| oxmysql 2.13.0 | `resources/[voltre]/voltre-deps/modules/oxmysql` | Overextended ([sources](https://github.com/overextended/oxmysql/tree/v2.13.0)) | LGPL-3.0 |
| image-js 0.35.6 | `resources/[voltre]/voltre-cache/image-js.js` | [image-js](https://github.com/image-js/image-js) | MIT |
| pma-voice | `resources/[voltre]/voltre-deps/modules/pma-voice` | AvarianKnight | GPL-3.0 |
| PolyZone | `resources/[voltre]/voltre-deps/modules/polyzone` | mkafrin | MIT |
| screenshot-basic | `resources/[voltre]/voltre-deps/modules/screenshot-basic` | Cfx.re | — |
| xsound, cron, sessionmanager, spawnmanager… | `resources/[voltre]/voltre-deps/modules/` | voir chaque module | — |

Une partie des icônes d'interface (`voltre-cache/images`, `voltre-ui/web/images`)
vient de [Font Awesome Free](https://fontawesome.com/license/free) (CC BY 4.0),
recolorées. Certains visuels de boutique et de tablette sont générés par IA.

> Les droits de chaque composant tiers appartiennent à leurs auteurs. Si vous
> êtes l'auteur d'un composant et souhaitez une modification de son inclusion,
> ouvrez une *issue*.

## Retiré de la version open source

Pour des raisons de droits et de sécurité, ces éléments **ne sont pas** inclus :

- **Apps lb-phone** (`voltre-crimenet`, `voltre-immo-app`, `voltre-taxi-app`) —
  dépendent de la ressource payante lb-phone.
- **Code d'autres auteurs** (`voltre-dealwp` de *Breze & Loaf*, `dz-valohud` de
  *Danzo*).
- **Contenu de jeu sous copyright** (maps `voltre-stream`, assets Valorant/CS,
  musiques des écrans de chargement).
- **Outil d'injection** (`[addon]/inject`) — exploit de runtime, contraire à la
  ToS FiveM.
- **Images de véhicules et de vêtements** (à générer avec `voltre-image-maker`),
  photos d'objets, marques réelles et visuels extraits du jeu.
- **Secrets** (clés de licence, webhooks Discord, clé serveur Cfx.re).

## Appels réseau

Tous les appels vers l'infrastructure Voltre (`api.voltre.fr`, heartbeat de
licence) et vers les webhooks Discord ont été **neutralisés**. La base ne
contacte aucun serveur externe et fonctionne de façon autonome.
