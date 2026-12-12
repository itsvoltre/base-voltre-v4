import React from 'react';
import { InventoryItem, ACCESSORY_SLOTS } from '../types';
import { nuiCallback } from './utils';
import { cacheImg } from '@shared/cacheVersion';
import { Icon } from '@/kit';
import DragSlot from './DragSlot';
import ItemGrid from './ItemGrid';

interface CenterPanelProps {
  accessories: Record<string, InventoryItem | null>;
  playerSex: 'male' | 'female';
  failedImages: React.MutableRefObject<Set<string>>;
  isDragging: boolean;
  dragItem: InventoryItem | null;
  dragSource: string | null;
  dropTarget: string | null;
  onMouseDown: (e: React.MouseEvent, item: InventoryItem, source: string) => void;
  onContextMenu: (e: React.MouseEvent, item: InventoryItem) => void;
  onDropTargetChange: (t: string | null) => void;
  /** Vide la case côté UI avant même la réponse du Lua : le vêtement retourne
   *  dans la grille sans attendre la reconstruction de l'inventaire. */
  onLocalUnequip: (slotKey: string) => void;
  /** Raccourcis 1-N : vrais slots de l'inventaire joueur (plage hotbarBase) */
  hotbarItems: (InventoryItem | null)[];
  hotbarBase: number;
  hideWeight?: boolean;
}

/** Zones de dépôt : on lâche un objet sur l'action. « Utiliser » est l'action
 *  principale, la seule en accent. */
const ACTION_BUTTONS = [
  { id: 'use', label: 'Utiliser', icon: 'touch_app', primary: true },
  { id: 'rename', label: 'Renommer', icon: 'edit', primary: false },
  { id: 'give', label: 'Donner', icon: 'volunteer_activism', primary: false },
  { id: 'drop', label: 'Jeter', icon: 'delete', primary: false },
];

const CenterPanel: React.FC<CenterPanelProps> = ({
  accessories, playerSex, failedImages,
  isDragging, dragItem, dragSource, dropTarget,
  onMouseDown, onContextMenu, onDropTargetChange, onLocalUnequip,
  hotbarItems, hotbarBase, hideWeight,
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
        title={equipped ? `${slot.label} : ${equipped.label}` : slot.label}
        placeholder={
          <img
            className="ni-equip-placeholder-img"
            src={cacheImg(slot.placeholderImg)}
            alt=""
            draggable={false}
          />
        }
        footer={<span className="ni-equip-label">{slot.label}</span>}
      />
    );
  };

  return (
    <div className="ni-center">
      {/* Actions — on y lâche l'objet tenu */}
      <div className="ni-action-buttons">
        {ACTION_BUTTONS.map(btn => (
          <div
            key={btn.id}
            className={`ni-action-btn ${btn.primary ? 'ni-action-primary' : ''} ${isDragging && dropTarget === `action-${btn.id}` ? 'ni-action-drop-hover' : ''}`}
            onMouseEnter={() => isDragging && onDropTargetChange(`action-${btn.id}`)}
            onMouseLeave={() => isDragging && onDropTargetChange(null)}
            title={`Glisser un objet ici : ${btn.label.toLowerCase()}`}
          >
            <Icon name={btn.icon} className="ni-action-btn-icon" />
            <span className="ni-action-btn-label">{btn.label}</span>
          </div>
        ))}
      </div>

      <div className="ni-equipment">
        {/* Deux colonnes de grandes cases, le ped (dessiné par le jeu au
            centre de l'écran) passe librement entre les deux. */}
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
              src={cacheImg('items/outfit.webp')}
              alt=""
              draggable={false}
            />
          }
          footer={<span className="ni-equip-label">Tenue</span>}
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

      {/* Vêtements : tout retirer, puis remettre la dernière tenue retirée */}
      <div className="ni-clothes-actions">
        <button type="button" className="vt-btn vt-btn-grow" onClick={() => nuiCallback('newInventory:removeAllClothes')}>
          <Icon name="checkroom" />
          <span>Tout enlever</span>
        </button>
        <button type="button" className="vt-btn vt-btn-grow" onClick={() => nuiCallback('newInventory:restoreLastOutfit')}>
          <Icon name="undo" />
          <span>Remettre</span>
        </button>
      </div>

      {/* Raccourcis — de vrais slots : l'objet y vit, il quitte la grille */}
      <ItemGrid
        id="left"
        items={[]}
        columns={hotbarItems.length}
        className="ni-hotbar-grid"
        slotItems={hotbarItems}
        slotOffset={hotbarBase}
        hotbarSlots={hotbarItems.length}
        playerSex={playerSex}
        failedImages={failedImages}
        isDragging={isDragging}
        dragItem={dragItem}
        dragSource={dragSource}
        dropTarget={dropTarget}
        onMouseDown={onMouseDown}
        onContextMenu={onContextMenu}
        onDropTargetChange={onDropTargetChange}
        hideWeight={hideWeight}
      />
    </div>
  );
};

export default React.memo(CenterPanel);
