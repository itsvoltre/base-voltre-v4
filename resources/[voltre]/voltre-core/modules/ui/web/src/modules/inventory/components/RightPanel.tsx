import React, { useMemo, useState, useCallback } from 'react';
import { Search, Package, Backpack, X } from 'lucide-react';
import { InventoryItem, FilterType, INVENTORY_FILTERS } from '../types';
import { nuiCallback } from './utils';
import ItemGrid from './ItemGrid';
import WeightGauge from './WeightGauge';

interface RightPanelProps {
  inventory: InventoryItem[];
  /** Disposition du coffre (index = case, null = vide). Prime sur `inventory` */
  slotItems?: (InventoryItem | null)[];
  title: string;
  weight: number;
  maxWeight: number;
  /** Cases fixes affichées (Config.Inventory.DefaultSlots / VehicleSlots) */
  maxSlots?: number;
  playerSex: 'male' | 'female';
  failedImages: React.MutableRefObject<Set<string>>;
  isDragging: boolean;
  dragItem: InventoryItem | null;
  dragSource: string | null;
  dropTarget: string | null;
  onMouseDown: (e: React.MouseEvent, item: InventoryItem, source: string) => void;
  onContextMenu: (e: React.MouseEvent, item: InventoryItem) => void;
  onDropTargetChange: (t: string | null) => void;
  hideWeight?: boolean;
  /** Le panneau montre un sac à dos plutôt qu'un coffre */
  bagMode?: boolean;
  onCloseBag?: () => void;
  /** Logo du serveur, comme en tête du panneau joueur */
  serverIcon?: string;
  serverName?: string;
}

/** Inventaire secondaire (coffres, véhicules, sacs) — même habillage plat que
 *  le panneau joueur, en miroir sur la droite. Il n'a pas de disposition en
 *  slots fixes : le contenu d'un coffre n'appartient pas au joueur. */
const RightPanel: React.FC<RightPanelProps> = ({
  inventory, slotItems, title, weight, maxWeight, maxSlots,
  playerSex, failedImages,
  isDragging, dragItem, dragSource, dropTarget,
  onMouseDown, onContextMenu, onDropTargetChange,
  hideWeight = false, bagMode = false, onCloseBag, serverIcon, serverName,
}) => {
  const [searchTerm, setSearchTerm] = useState('');
  const [activeFilter, setActiveFilter] = useState<FilterType>('all');

  const matches = useCallback((item: InventoryItem) => {
    const term = searchTerm.toLowerCase();
    const matchesSearch = !term ||
      String(item.label || '').toLowerCase().includes(term) ||
      String(item.name || '').toLowerCase().includes(term);
    let matchesFilter = true;
    if (activeFilter === 'weapon') matchesFilter = item.type === 'weapon';
    else if (activeFilter === 'clothes') matchesFilter = item.type === 'accessory';
    else if (activeFilter === 'food') matchesFilter = item.type === 'item';
    return matchesSearch && matchesFilter;
  }, [searchTerm, activeFilter]);

  const filtered = useMemo(() => inventory.filter(matches), [inventory, matches]);

  /* Comme le panneau joueur : filtrer vide les cases qui ne correspondent pas,
     la disposition du coffre ne bouge jamais. */
  const filteredSlots = useMemo(() => {
    if (!slotItems) return undefined;
    const active = !!searchTerm || activeFilter !== 'all';
    if (!active) return slotItems;
    return slotItems.map(item => (item && matches(item) ? item : null));
  }, [slotItems, matches, searchTerm, activeFilter]);

  const handleSearchFocus = useCallback(() => { nuiCallback('newInventory:searchFocus'); }, []);
  const handleSearchBlur = useCallback(() => { nuiCallback('newInventory:searchBlur'); }, []);

  return (
    <div className="ni-panel ni-right ni-flat">
      <div className="ni-panel-header">
        <div className="ni-panel-title">
          {/* Même en-tête que le panneau joueur : le logo du serveur s'il est
              défini, l'icône du type de contenant sinon. */}
          <div className={`ni-panel-title-icon ${serverIcon ? 'ni-panel-title-logo' : ''}`}>
            {serverIcon
              ? <img src={serverIcon} alt={serverName || ''} draggable={false} onError={(e) => { (e.currentTarget as HTMLImageElement).style.display = 'none'; }} />
              : (bagMode ? <Backpack size={18} /> : <Package size={18} />)
            }
          </div>
          <h2>{title || (bagMode ? 'Sac' : 'Coffre')}</h2>
        </div>
        <div className="ni-panel-header-right">
          <WeightGauge weight={weight} maxWeight={maxWeight} />
          {bagMode && onCloseBag && (
            <button className="ni-bag-close-btn" onClick={onCloseBag} title="Fermer le sac">
              <X size={16} />
            </button>
          )}
        </div>
      </div>

      <div className="ni-search-row">
        <div className="ni-search-input">
          <Search size={16} />
          <input
            type="text"
            placeholder="Rechercher un item..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            onFocus={handleSearchFocus}
            onBlur={handleSearchBlur}
          />
        </div>
        <div className="ni-filters">
          {INVENTORY_FILTERS.map(f => (
            <button
              key={f.key}
              className={`ni-filter-btn ${activeFilter === f.key ? 'active' : ''}`}
              onClick={() => setActiveFilter(f.key)}
              title={f.tip}
            >
              <f.icon className="ni-filter-icon" size={17} strokeWidth={2} aria-label={f.tip} />
            </button>
          ))}
        </div>
      </div>

      {/* Grille à cases fixes, comme l'inventaire joueur. La disposition
          appartient au coffre — elle est partagée par ceux qui l'ouvrent et
          sauvegardée par cacheKey côté serveur. */}
      <ItemGrid
        id="right"
        items={filtered}
        slots={maxSlots}
        slotItems={filteredSlots}
        emptyText="Vide"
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

export default React.memo(RightPanel);
