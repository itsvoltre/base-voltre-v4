import React from 'react';
import { MousePointerClick } from 'lucide-react';
import { InventoryItem, ACCESSORY_SLOTS } from '../types';
import { nuiCallback } from './utils';
import { cacheImg } from '@shared/cacheVersion';
import DragSlot from './DragSlot';

interface CenterPanelProps {
  accessories: Record<string, InventoryItem | null>;
  playerSex: 'male' | 'female';
  failedImages: React.MutableRefObject<Set<string>>;
  isDragging: boolean;
  dragItem: InventoryItem | null;
  dropTarget: string | null;
  onMouseDown: (e: React.MouseEvent, item: InventoryItem, source: string) => void;
  onDropTargetChange: (t: string | null) => void;
  /** Vide la case côté UI avant même la réponse du Lua : le vêtement retourne
   *  dans la grille sans attendre la reconstruction de l'inventaire. */
  onLocalUnequip: (slotKey: string) => void;
}

const ACTION_BUTTONS = [
  { id: 'use', label: 'Utiliser', color: '#10b981' },
  { id: 'rename', label: 'Renommer', color: '#3b82f6' },
  { id: 'give', label: 'Donner', color: '#f59e0b' },
  { id: 'drop', label: 'Jeter', color: '#ef4444' },
];

const CenterPanel: React.FC<CenterPanelProps> = ({
  accessories, playerSex, failedImages,
  isDragging, dropTarget,
  onMouseDown, onDropTargetChange, onLocalUnequip,
}) => {
  const outfit = accessories['outfit'] || null;
  const renderEquipSlot = (slot: typeof ACCESSORY_SLOTS[number]) => {
    const equipped = accessories[slot.key];
    return (
      <DragSlot
        key={slot.key}
        slotId={`equip-${slot.key}`}
        item={equipped}
        playerSex={playerSex}
        failedImages={failedImages}
        isDragging={isDragging}
        dropTarget={dropTarget}
        onDropTargetChange={onDropTargetChange}
        onMouseDown={onMouseDown}
        onDoubleClick={equipped ? () => {
          onLocalUnequip(slot.key);
          nuiCallback('newInventory:removeAccessory', { type: equipped.type2 || slot.key, item: null });
        } : undefined}
        className={`ni-equip-slot ${equipped ? 'ni-equipped' : ''}`}
        dataSlot={slot.key}
        title={equipped ? `${slot.label}: ${equipped.label}` : slot.label}
        /* Plus de libelle sous la case : le pictogramme parle de lui-meme et
           l'intitule reste dans l'infobulle du slot (title, ci-dessus). */
        placeholder={
          <img
            className="ni-equip-placeholder-img"
            src={cacheImg(slot.placeholderImg)}
            alt={slot.label}
            draggable={false}
          />
        }
      />
    );
  };

  return (
    <div className="ni-center">
      <div className="ni-equipment">
        {/* Deux colonnes de slots, le ped passe librement entre les deux —
            aucun fond n'est peint derrière lui. */}
        <div className="ni-equip-slots">
          <div className="ni-equip-col ni-equip-col-left">
            {ACCESSORY_SLOTS.filter(s => s.side === 'left').map(renderEquipSlot)}
          </div>
          <div className="ni-equip-col ni-equip-col-right">
            {ACCESSORY_SLOTS.filter(s => s.side === 'right').map(renderEquipSlot)}
          </div>
        </div>

        {/* Tenue complète — entre les deux colonnes, au-dessus du ped */}
        <DragSlot
          slotId="equip-outfit"
          item={outfit}
          playerSex={playerSex}
          failedImages={failedImages}
          isDragging={isDragging}
          dropTarget={dropTarget}
          onDropTargetChange={onDropTargetChange}
          onMouseDown={onMouseDown}
          onDoubleClick={outfit ? () => {
            onLocalUnequip('outfit');
            nuiCallback('newInventory:useItem', { item: outfit, count: 1 });
          } : undefined}
          className={`ni-equip-slot ni-outfit-slot ${outfit ? 'ni-equipped' : ''}`}
          title={outfit ? `Tenue : ${outfit.label}` : 'Tenue'}
          placeholder={
            <img
              className="ni-equip-placeholder-img"
              src={cacheImg('outfit.webp')}
              alt="Tenue"
              draggable={false}
            />
          }
        />

        {isDragging && (
          <div
            className={`ni-character ${dropTarget === 'character' ? 'ni-drop-hover' : ''}`}
            onMouseEnter={() => onDropTargetChange('character')}
            onMouseLeave={() => dropTarget === 'character' && onDropTargetChange(null)}
          >
            <div className="ni-character-hint">
              <span>Utiliser</span>
            </div>
          </div>
        )}
      </div>

      {/* Action Buttons — libellé seul, sans icône */}
      <div className="ni-action-buttons">
        {ACTION_BUTTONS.map(btn => (
          <div
            key={btn.id}
            className={`ni-action-btn ${isDragging && dropTarget === `action-${btn.id}` ? 'ni-action-drop-hover' : ''}`}
            style={{ '--action-color': btn.color } as React.CSSProperties}
            onMouseEnter={() => isDragging && onDropTargetChange(`action-${btn.id}`)}
            onMouseLeave={() => isDragging && onDropTargetChange(null)}
            title={btn.label}
          >
            <span className="ni-action-btn-label">{btn.label}</span>
          </div>
        ))}
      </div>
    </div>
  );
};

export default React.memo(CenterPanel);
