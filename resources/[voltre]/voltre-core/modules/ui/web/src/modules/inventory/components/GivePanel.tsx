import React, { useCallback, useEffect, useRef } from 'react';
import { nuiCallback } from './utils';

import { Icon } from '@/kit';
export interface NearbyPlayer {
  /** Id serveur du joueur visé — c'est lui qui part au Lua pour le don.
   *  Négatif pour un ped de test posé par /testinventoryped. */
  serverId: number;
  name: string;
}

interface GivePanelProps {
  players: NearbyPlayer[];
  isDragging: boolean;
  dropTarget: string | null;
  onDropTargetChange: (t: string | null) => void;
}

/** Cible du dépôt pour un joueur donné — l'id voyage dans le nom de la cible,
 *  c'est ce qui distingue une case de sa voisine pendant un glisser.
 *  Inventory.tsx le relit avec le même préfixe au moment du lâcher. */
function giveDropTarget(serverId: number): string {
  return `give-player-${serverId}`;
}

/** Don rapide — colonne de droite quand aucun coffre n'est ouvert.
 *
 *  Les peds des joueurs à portée sont dessinés par le jeu, pas par la page : on
 *  ne peut donc pas les mettre en page en CSS. C'est l'inverse qui se passe —
 *  la grille se dispose normalement, puis chaque case est mesurée et son
 *  rectangle envoyé au Lua, qui y pose son ped et en déduit sa taille. La mise
 *  en page reste ainsi la seule source de vérité, à n'importe quelle
 *  résolution. */
const GivePanel: React.FC<GivePanelProps> = ({ players, isDragging, dropTarget, onDropTargetChange }) => {
  const cellRefs = useRef<Map<number, HTMLDivElement>>(new Map());

  const setCellRef = useCallback((serverId: number) => (el: HTMLDivElement | null) => {
    if (el) cellRefs.current.set(serverId, el);
    else cellRefs.current.delete(serverId);
  }, []);

  const sendLayout = useCallback(() => {
    const { innerWidth: vw, innerHeight: vh } = window;
    if (!vw || !vh) return;

    const cells = players.flatMap(player => {
      const el = cellRefs.current.get(player.serverId);
      if (!el) return [];
      const rect = el.getBoundingClientRect();
      if (!rect.width || !rect.height) return [];
      return [{
        id: player.serverId,
        x: rect.left / vw,
        y: rect.top / vh,
        w: rect.width / vw,
        h: rect.height / vh,
      }];
    });

    if (cells.length > 0) nuiCallback('newInventory:giveLayout', { cells });
  }, [players]);

  useEffect(() => {
    /* Après la passe de mise en page, sinon les rectangles sont vides. Une
       seconde mesure différée rattrape un ajustement tardif (police, barre de
       défilement) sans attendre un redimensionnement. */
    const frame = requestAnimationFrame(sendLayout);
    const settle = setTimeout(sendLayout, 250);
    window.addEventListener('resize', sendLayout);

    return () => {
      cancelAnimationFrame(frame);
      clearTimeout(settle);
      window.removeEventListener('resize', sendLayout);
    };
  }, [sendLayout]);

  /* Le panneau vit dans un onglet du hub : quand on le quitte, la liste vide
     dit au Lua de retirer les mannequins, sinon ils resteraient dessinés
     par-dessus l'onglet suivant. */
  useEffect(() => () => { nuiCallback('newInventory:giveLayout', { cells: [] }); }, []);

  return (
      <div className="ni-give-grid">
        {players.map(player => {
          const target = giveDropTarget(player.serverId);
          const isHover = dropTarget === target;

          return (
            <div className="ni-give-cell" key={player.serverId}>
              {/* Case mesurée : c'est elle que le Lua remplit avec le ped */}
              <div className="ni-give-ped" ref={setCellRef(player.serverId)}>
                {/* La zone de dépôt ne se révèle que pendant un glisser, sinon
                    elle voilerait le ped. Elle reste montée pour que la case
                    garde sa taille et sa mesure. */}
                <div
                  className={`ni-give-drop ${isDragging ? 'ni-give-drop-active' : ''} ${isHover ? 'ni-drop-hover' : ''}`}
                  onMouseEnter={() => isDragging && onDropTargetChange(target)}
                  onMouseLeave={() => isHover && onDropTargetChange(null)}
                >
                  <span className="ni-give-drop-hint">Donner</span>
                </div>
              </div>
            </div>
          );
        })}
      </div>
  );
};

export default React.memo(GivePanel);
