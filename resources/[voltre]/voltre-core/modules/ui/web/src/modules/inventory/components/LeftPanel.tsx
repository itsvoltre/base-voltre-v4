import React, { useMemo, useCallback } from 'react';
import { Search, Boxes } from 'lucide-react';
import { InventoryItem, FilterType, BagInfoMap, BackpackPreview, INVENTORY_FILTERS } from '../types';
import { nuiCallback } from './utils';
import ItemGrid from './ItemGrid';
import WeightGauge from './WeightGauge';

interface LeftPanelProps {
  inventory: InventoryItem[];
  title: string;
  weight: number;
  maxWeight: number;
  searchTerm: string;
  activeFilter: FilterType;
  playerSex: 'male' | 'female';
  failedImages: React.MutableRefObject<Set<string>>;
  isDragging: boolean;
  dragItem: InventoryItem | null;
  dragSource: string | null;
  dropTarget: string | null;
  bagInfo: BagInfoMap;
  bagPreviews: Record<string, BackpackPreview>;
  equippedBagId: string | number | null;
  onSearchChange: (v: string) => void;
  onFilterChange: (f: FilterType) => void;
  onMouseDown: (e: React.MouseEvent, item: InventoryItem, source: string) => void;
  onContextMenu: (e: React.MouseEvent, item: InventoryItem) => void;
  onDropTargetChange: (t: string | null) => void;
  onOpenBag: (item: InventoryItem) => void;
  onFetchBagPreview: (item: InventoryItem) => void;
  hideWeight?: boolean;
  serverIcon?: string;
  serverName?: string;
  /** Nombre de slots fixes de l'inventaire joueur (Config.Inventory.MaxSlots) */
  maxSlots?: number;
  /** Disposition des items dans les slots (index = slot, null = vide) */
  slotItems?: (InventoryItem | null)[];
  /** Contenu des cases d'utilisation, sous la grille (touches 1-N) */
  hotbarItems?: (InventoryItem | null)[];
  /** Index du premier slot de la barre d'utilisation dans la disposition */
  hotbarBase?: number;
}

const LeftPanel: React.FC<LeftPanelProps> = ({
  inventory, title, weight, maxWeight,
  searchTerm, activeFilter, playerSex, failedImages,
  isDragging, dragItem, dragSource, dropTarget,
  bagInfo, bagPreviews, equippedBagId,
  onSearchChange, onFilterChange,
  onMouseDown, onContextMenu, onDropTargetChange,
  onOpenBag, onFetchBagPreview, hideWeight = false,
  serverIcon, serverName, maxSlots, slotItems, hotbarItems, hotbarBase = 0,
}) => {
  const matches = useCallback((item: InventoryItem) => {
    const matchesSearch = !searchTerm ||
      String(item.label || '').toLowerCase().includes(searchTerm.toLowerCase()) ||
      String(item.name || '').toLowerCase().includes(searchTerm.toLowerCase());
    let matchesFilter = true;
    if (activeFilter === 'weapon') matchesFilter = item.type === 'weapon';
    else if (activeFilter === 'clothes') matchesFilter = item.type === 'accessory';
    else if (activeFilter === 'food') matchesFilter = item.type === 'item';
    return matchesSearch && matchesFilter;
  }, [searchTerm, activeFilter]);

  const filtered = useMemo(() => inventory.filter(matches), [inventory, matches]);

  /* En mode slots on garde chaque item à sa place : filtrer vide simplement
     les cases qui ne correspondent pas, la disposition ne bouge jamais. */
  const filteredSlots = useMemo(() => {
    if (!slotItems) return undefined;
    const active = !!searchTerm || activeFilter !== 'all';
    if (!active) return slotItems;
    return slotItems.map(item => (item && matches(item) ? item : null));
  }, [slotItems, matches, searchTerm, activeFilter]);

  const handleSearchFocus = useCallback(() => { nuiCallback('newInventory:searchFocus'); }, []);
  const handleSearchBlur = useCallback(() => { nuiCallback('newInventory:searchBlur'); }, []);

  return (
    <div className="ni-panel ni-left ni-flat">
      <div className="ni-panel-header">
        <div className="ni-panel-title">
          <div className={`ni-panel-title-icon ${serverIcon ? 'ni-panel-title-logo' : ''}`}>
            {serverIcon
              ? <img src={serverIcon} alt={serverName || ''} draggable={false} onError={(e) => { (e.currentTarget as HTMLImageElement).style.display = 'none'; }} />
              : <Boxes size={19} />
            }
          </div>
          <h2>{title}</h2>
        </div>
        <WeightGauge weight={weight} maxWeight={maxWeight} />
      </div>

      <div className="ni-search-row">
        <div className="ni-search-input">
          <Search size={16} />
          <input
            type="text"
            placeholder="Rechercher un item..."
            value={searchTerm}
            onChange={(e) => onSearchChange(e.target.value)}
            onFocus={handleSearchFocus}
            onBlur={handleSearchBlur}
          />
        </div>
        <div className="ni-filters">
          {INVENTORY_FILTERS.map(f => (
            <button
              key={f.key}
              className={`ni-filter-btn ${activeFilter === f.key ? 'active' : ''}`}
              onClick={() => onFilterChange(f.key)}
              title={f.tip}
            >
              <f.icon className="ni-filter-icon" size={17} strokeWidth={2} aria-label={f.tip} />
            </button>
          ))}
        </div>
      </div>

      <ItemGrid
        id="left"
        items={filtered}
        playerSex={playerSex}
        failedImages={failedImages}
        isDragging={isDragging}
        dragItem={dragItem}
        dragSource={dragSource}
        dropTarget={dropTarget}
        onMouseDown={onMouseDown}
        onContextMenu={onContextMenu}
        onDropTargetChange={onDropTargetChange}
        showBagFeatures
        bagInfo={bagInfo}
        bagPreviews={bagPreviews}
        equippedBagId={equippedBagId}
        onOpenBag={onOpenBag}
        onFetchBagPreview={onFetchBagPreview}
        hideWeight={hideWeight}
        slots={maxSlots}
        slotItems={filteredSlots}
      />

      {/* Cases d'utilisation — sous la grille, plus larges et numérotées.
          Ce sont de vrais slots d'inventaire : l'item y vit, il n'est pas
          dupliqué depuis la grille. La recherche ne les filtre pas, la barre
          doit rester lisible en permanence. */}
      {hotbarItems && (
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
      )}
    </div>
  );
};

export default React.memo(LeftPanel);
