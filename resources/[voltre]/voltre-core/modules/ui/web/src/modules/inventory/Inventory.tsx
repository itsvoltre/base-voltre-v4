import React, { useState, useEffect, useCallback, useRef, useMemo } from 'react';
import { generateAccentVars } from '@/utils/accentColors';
import { soundManager } from '@core/SoundManager';
import {
  InventoryItem, FilterType, CraftRecipe, SettingDef, OptionsData, SocietyInfo,
  OutfitHubData, BackpackData, BackpackPreview, BagInfoMap, MetabolismData,
  isBagItem,
  getAccessoryDataKey, getAccessorySlotKey, normalizeToDataKey,
  getItemSlotKey, buildSlotItems,
} from './types';
import { nuiCallback, getItemImageSrc, handleImgError, KEVLAR_ITEM_NAMES } from './components/utils';
import LeftPanel from './components/LeftPanel';
import CenterPanel from './components/CenterPanel';
import RightPanel from './components/RightPanel';
import GivePanel, { NearbyPlayer } from './components/GivePanel';
import HubPanel from './components/HubPanel';
import ContextMenu from './components/ContextMenu';
import { Icon } from '@/kit';
import './Inventory.css';
import './InventoryV3.css';

/** Au-delà, la disposition est élaguée des items qui ne sont plus en inventaire */
const SLOT_LAYOUT_MAX_ENTRIES = 200;

/** Nombre de cases de la barre d'utilisation (touches 1-N), sous le personnage */
const HOTBAR_SLOTS = 5;

/** Les cases d'utilisation vivent dans la même disposition que la grille, sur
 *  une plage d'index qui lui est réservée : un item posé là n'est plus dans la
 *  grille, il n'existe qu'à un seul endroit. */
const HOTBAR_SLOT_BASE = 200;

/** Anciennes cases 1-5 en tête de grille : leurs binds doivent être libérés */
const LEGACY_HOTBAR_SLOTS = 5;

/** Grille de repère (outil de mise en page) : passer à false pour la masquer */
const SHOW_DEBUG_GRID = false;

interface InventoryProps {
  visible: boolean;
  onClose: () => void;
  primaryColor: string;
  serverIcon?: string;
  serverName?: string;
}

/** En-tête des fenêtres de l'inventaire (renommer, quantité) : vignette
 *  claire de l'item, sur-titre à l'accent, nom, puis le filet accent du
 *  creator. */
const ModalHeader: React.FC<{
  item: InventoryItem;
  playerSex: 'male' | 'female';
  failedImages: React.MutableRefObject<Set<string>>;
  eyebrow: string;
  onClose: () => void;
}> = ({ item, playerSex, failedImages, eyebrow, onClose }) => {
  return (
    <>
      <div className="ni-modal-header">
        <div className="ni-modal-thumb">
          <img
            src={getItemImageSrc(item, playerSex, failedImages.current)}
            alt=""
            onError={(e) => handleImgError(e, item, failedImages.current)}
            draggable={false}
          />
        </div>
        <div className="ni-modal-heading">
          <span className="ni-modal-eyebrow">{eyebrow}</span>
          <span className="ni-modal-title">{item.metadata?.title || item.label || item.name}</span>
        </div>
        <button type="button" className="ni-modal-close" onClick={onClose} aria-label="Fermer">
          <Icon name="close" size={15} />
        </button>
      </div>
      <div className="ni-modal-sep" aria-hidden />
    </>
  );
};

const Inventory: React.FC<InventoryProps> = ({ visible, onClose, primaryColor, serverIcon, serverName }) => {
  /* ---- Visibility state ---- */
  const [hiding, setHiding] = useState(false);
  const [mounted, setMounted] = useState(false);
  /* Animation d'entrée terminée : on retire .ni-showing pour libérer les
     calques (will-change) et les animations qui ne servent plus. */
  const [entered, setEntered] = useState(false);
  /* DA du 11/12/2026 : l'accent ne colore que les boutons principaux, les
     jauges et l'élément choisi. Les teintes --ni-accent-N servaient de fonds de
     cases et de blocs : elles deviennent des blancs translucides. */
  const niAccentVars = useMemo(() => {
    const vars = generateAccentVars('--ni-accent', primaryColor);
    for (const key of Object.keys(vars)) {
      const step = /^--ni-accent-(\d+)$/.exec(key);
      if (step) vars[key] = `rgba(255, 255, 255, ${Math.min(0.04 + Number(step[1]) * 0.004, 0.3).toFixed(3)})`;
    }
    vars['--ni-accent-70w'] = 'rgba(255, 255, 255, 0.85)';
    vars['--vt-accent'] = vars['--ni-accent'];
    return vars;
  }, [primaryColor]);

  /* ---- Inventory data ---- */
  const [playerSex, setPlayerSex] = useState<'male' | 'female'>('male');
  const [leftInventory, setLeftInventory] = useState<InventoryItem[]>([]);
  const [rightInventory, setRightInventory] = useState<InventoryItem[]>([]);
  const [leftTitle, setLeftTitle] = useState('Inventaire');
  const [rightTitle, setRightTitle] = useState('');
  const [leftWeight, setLeftWeight] = useState(0);
  const [leftMaxWeight, setLeftMaxWeight] = useState(0);
  const [rightWeight, setRightWeight] = useState(0);
  const [rightMaxWeight, setRightMaxWeight] = useState(0);
  /** Cases affichées par l'inventaire secondaire (Config.Inventory.DefaultSlots) */
  const [rightMaxSlots, setRightMaxSlots] = useState(30);
  const [rightVisible, setRightVisible] = useState(false);

  /* ---- Slots (grille à emplacements fixes) ---- */
  /** Nombre de slots de l'inventaire joueur — vient de Config.Inventory.MaxSlots */
  const [maxSlots, setMaxSlots] = useState(40);
  /** Disposition choisie par le joueur : clé item → index de slot. Chargée
   *  depuis la DB à l'ouverture, renvoyée au serveur à chaque déplacement. */
  const [slotLayout, setSlotLayout] = useState<Record<string, number>>({});
  const slotSaveTimer = useRef<ReturnType<typeof setTimeout> | null>(null);
  const pendingSlotLayout = useRef<Record<string, number> | null>(null);

  /** Même mécanique pour l'inventaire secondaire : le coffre garde ses items
   *  à la case où on les a posés. La disposition appartient au coffre, pas au
   *  joueur — elle est chargée et sauvegardée par cacheKey côté Lua. */
  const [rightSlotLayout, setRightSlotLayout] = useState<Record<string, number>>({});
  const rightSlotSaveTimer = useRef<ReturnType<typeof setTimeout> | null>(null);
  const pendingRightSlotLayout = useRef<Record<string, number> | null>(null);

  /* ---- Don rapide : joueurs à portée, affichés à la place du panneau droit ---- */
  const [nearbyPlayers, setNearbyPlayers] = useState<NearbyPlayer[]>([]);

  /* ---- UI state ---- */
  const [searchTerm, setSearchTerm] = useState('');
  const [activeFilter, setActiveFilter] = useState<FilterType>('all');
  const [contextMenu, setContextMenu] = useState<{ item: InventoryItem; x: number; y: number } | null>(null);
  const [accessories, setAccessories] = useState<Record<string, InventoryItem | null>>({});
  /* Miroir de `accessories` : le lâcher est traité depuis un effet dont la
     fermeture peut dater d'un rendu précédent. */
  const accessoriesRef = useRef(accessories);
  useEffect(() => { accessoriesRef.current = accessories; }, [accessories]);
  const [notification, setNotification] = useState<{ text: string; time: number } | null>(null);
  const [isLoading, setIsLoading] = useState(false);

  /* ---- Drag state ---- */
  const [dragItem, setDragItem] = useState<InventoryItem | null>(null);
  const [dragSource, setDragSource] = useState<string | null>(null);
  const [dragPos, setDragPos] = useState({ x: 0, y: 0 });
  const [isDragging, setIsDragging] = useState(false);
  const [dropTarget, setDropTarget] = useState<string | null>(null);

  /* ---- Rename state ---- */
  const [renameItem, setRenameItem] = useState<InventoryItem | null>(null);
  const [renameValue, setRenameValue] = useState('');
  const renameInputRef = useRef<HTMLInputElement>(null);

  /* ---- Quantity dialog state ---- */
  const [quantityDialog, setQuantityDialog] = useState<{
    item: InventoryItem;
    from: string;
    to: string;
    max: number;
    targetFreeKg?: number;
    noSpace?: boolean;
    /** Don rapide : à qui, une fois la quantité choisie */
    giveTargetId?: number;
  } | null>(null);
  const [quantityValue, setQuantityValue] = useState('1');
  const quantityInputRef = useRef<HTMLInputElement>(null);

  /* ---- Hub state ---- */
  const [playerName, setPlayerName] = useState('');
  const [playerId, setPlayerId] = useState('');
  const [playerUniqueId, setPlayerUniqueId] = useState('');
  const [playerJob, setPlayerJob] = useState('');
  const [playerMoney, setPlayerMoney] = useState(0);
  const [playerDirtyMoney, setPlayerDirtyMoney] = useState(0);
  const [playerBank, setPlayerBank] = useState(0);
  const [craftRecipes, setCraftRecipes] = useState<CraftRecipe[]>([]);
  const [craftingId, setCraftingId] = useState<string | null>(null);
  const [craftProgress, setCraftProgress] = useState(0);
  const [craftTableId, setCraftTableId] = useState<string | null>(null);
  const [craftTableBased, setCraftTableBased] = useState(false);
  const [settings, setSettings] = useState<SettingDef[]>([]);
  const [optionsData, setOptionsData] = useState<OptionsData | null>(null);
  const [societies, setSocieties] = useState<SocietyInfo[]>([]);
  const [hideWeight, setHideWeight] = useState(false);

  /* ---- Metabolism state ---- */
  const [metabolismData, setMetabolismData] = useState<MetabolismData | null>(null);

  /* ---- Outfit state ---- */
  const [outfitData, setOutfitData] = useState<OutfitHubData | null>(null);
  const [outfitAssemblerSlots, setOutfitAssemblerSlots] = useState<Record<string, InventoryItem | null>>({});
  const [outfitResultSlot, setOutfitResultSlot] = useState<InventoryItem | null>(null);

  /* ---- Admin permissions ---- */
  const [isFounder, setIsFounder] = useState(false);
  const [isStaff, setIsStaff] = useState(false);

  /* ---- Backpack state ---- */
  const [backpackData, setBackpackData] = useState<BackpackData | null>(null);
  const [bagMode, setBagMode] = useState<{ enabled: boolean; clotheId?: number | string }>({ enabled: false });
  const [bagInfo, setBagInfo] = useState<BagInfoMap>({});
  const [equippedBagId, setEquippedBagId] = useState<string | number | null>(null);
  const [bagPreviews, setBagPreviews] = useState<Record<string, BackpackPreview>>({});

  /* ---- Kevlar state ---- */
  const [kevlarEquipped, setKevlarEquipped] = useState(false);
  const [kevlarExtraId, setKevlarExtraId] = useState<string | number | null>(null);

  /* ---- Refs ---- */
  const notifTimerRef = useRef<ReturnType<typeof setTimeout> | null>(null);
  const failedImages = useRef<Set<string>>(new Set());
  const fetchedBagKeys = useRef<Set<string>>(new Set());

  /* ---- Animation class: showing when visible & not hiding ---- */
  useEffect(() => {
    if (visible && !hiding) {
      setMounted(true);
      // Force document focus so keydown events work immediately without clicking
      // This fixes the issue where players had to click before being able to close
      const focusDoc = (retries = 0) => {
        window.focus();
        document.body.focus();
        if (retries < 5 && document.activeElement !== document.body) {
          setTimeout(() => focusDoc(retries + 1), 50);
        }
      };
      setTimeout(() => focusDoc(), 30);
    }
    if (!visible) {
      setMounted(false);
    }
  }, [visible, hiding]);

  /* Durée de la cascade d'entrée la plus longue (~0,52 s + délais) */
  useEffect(() => {
    if (!mounted || hiding) { setEntered(false); return; }
    const timer = setTimeout(() => setEntered(true), 750);
    return () => clearTimeout(timer);
  }, [mounted, hiding]);

  /* ---- NUI message handler ---- */
  useEffect(() => {
    const handleMessage = (event: MessageEvent) => {
      const { action, data, type } = event.data;
      const msgType = action || type;

      switch (msgType) {
        case 'newInventory:open':
          if (data?.playerSex) setPlayerSex(data.playerSex);
          if (data?.bagInfo) setBagInfo(data.bagInfo);
          if (data?.equippedBagId !== undefined) setEquippedBagId(data.equippedBagId);
          if (typeof data?.maxSlots === 'number' && data.maxSlots > 0) setMaxSlots(data.maxSlots);
          /* Lua encode une table vide en `[]` : on ne garde qu'un vrai objet */
          if (data?.slotLayout && !Array.isArray(data.slotLayout) && typeof data.slotLayout === 'object') {
            setSlotLayout(data.slotLayout);
          }
          // demande un re-sync du métabolisme (sécurise le 1er ouverture)
          nuiCallback('metabolism:requestSync');
          if (data?.isFounder !== undefined) setIsFounder(!!data.isFounder);
          if (data?.isStaff !== undefined) setIsStaff(!!data.isStaff);
          break;

        case 'newInventory:close':
          setRightVisible(false);
          setRightTitle('');
          setRightSlotLayout({});
          setNearbyPlayers([]);
          setLeftWeight(0);
          setLeftMaxWeight(0);
          setRightWeight(0);
          setRightMaxWeight(0);
          setSearchTerm('');
          setActiveFilter('all');
          setContextMenu(null);
          setRenameItem(null);
          setBagMode({ enabled: false });
          setBagPreviews({});
          fetchedBagKeys.current.clear();
          setOutfitAssemblerSlots({});
          setOutfitResultSlot(null);
          break;

        case 'newInventory:setLeft':
          if (data?.inventory && Array.isArray(data.inventory)) setLeftInventory(data.inventory);
          break;

        case 'newInventory:setRight':
          if (data?.inventory && Array.isArray(data.inventory)) setRightInventory(data.inventory);
          break;

        case 'newInventory:setLeftWeight':
          if (data?.weight !== undefined) setLeftWeight(parseFloat(data.weight) || 0);
          break;
        case 'newInventory:setMaxLeftWeight':
          if (data?.weight !== undefined) setLeftMaxWeight(parseFloat(data.weight) || 0);
          break;
        case 'newInventory:setRightWeight':
          if (data?.weight !== undefined) setRightWeight(parseFloat(data.weight) || 0);
          break;
        case 'newInventory:setMaxRightWeight':
          if (data?.weight !== undefined) setRightMaxWeight(parseFloat(data.weight) || 0);
          break;
        case 'newInventory:setRightSlots': {
          const slots = parseInt(data?.slots, 10);
          if (slots > 0) setRightMaxSlots(slots);
          break;
        }

        case 'newInventory:setRightLayout':
          /* Lua encode une table vide en `[]` : on ne garde qu'un vrai objet */
          setRightSlotLayout(
            data?.layout && !Array.isArray(data.layout) && typeof data.layout === 'object'
              ? data.layout
              : {},
          );
          break;

        case 'newInventory:setNearbyPlayers':
          /* Lua encode une liste vide en `[]` comme un objet vide : on ne garde
             que ce qui est réellement un tableau. */
          setNearbyPlayers(Array.isArray(data?.players)
            ? data.players
                .filter((p: any) => typeof p?.serverId === 'number')
                .map((p: any) => ({ serverId: p.serverId, name: p.name || 'Joueur' }))
            : []);
          break;

        case 'newInventory:setLeftTitle':
          if (data?.title !== undefined) setLeftTitle(data.title || 'Inventaire');
          break;
        case 'newInventory:setRightTitle':
          if (data?.title !== undefined) {
            setRightTitle(data.title || '');
            setRightVisible(!!data.title);
          }
          break;

        case 'newInventory:disableRight':
          setRightVisible(false);
          setRightTitle('');
          setRightWeight(0);
          setRightMaxWeight(0);
          setRightSlotLayout({});
          break;

        /* newInventory:setShortcut n'est plus traité : les touches 1-5 suivent
           les 5 premiers slots de l'inventaire, c'est l'UI qui pilote les binds
           (voir la synchro plus bas), plus l'inverse. */

        case 'newInventory:setAccessory': {
          const { type: accType, item } = data || {};
          //console.log('[DEBUG UI setAccessory] accType:', accType, 'item:', item);
          if (accType) {
            const slotKey = getAccessorySlotKey(accType);
            //console.log('[DEBUG UI setAccessory] slotKey:', slotKey, 'item.name:', item?.name);
            setAccessories(prev => {
              const next = { ...prev, [slotKey]: item?.name !== 'none' ? item : null };
              //console.log('[DEBUG UI setAccessory] Updated accessories:', next);
              return next;
            });
          }
          break;
        }

        case 'newInventory:sendMessage':
          if (data?.message?.text) showNotification(data.message.text, data.time || 3000);
          break;

        /* ---- Hub messages ---- */
        case 'newInventory:setPlayerInfo':
          if (data?.name !== undefined) setPlayerName(data.name);
          if (data?.id !== undefined) setPlayerId(data.id);
          if (data?.uniqueId !== undefined) setPlayerUniqueId(data.uniqueId);
          if (data?.job !== undefined) setPlayerJob(data.job);
          if (data?.money !== undefined) setPlayerMoney(data.money);
          if (data?.dirtycash !== undefined) setPlayerDirtyMoney(data.dirtycash);
          if (data?.bank !== undefined) setPlayerBank(data.bank);
          break;

        case 'newInventory:setCraftRecipes':
          if (Array.isArray(data?.recipes)) setCraftRecipes(data.recipes);
          if (data?.tableId !== undefined) setCraftTableId(data.tableId);
          if (data?.tableBased !== undefined) setCraftTableBased(data.tableBased);
          break;

        case 'newInventory:setOutfitData':
          if (data) setOutfitData(data as OutfitHubData);
          break;

        case 'newInventory:outfitAssembleResult': {
          const outfitItem = data?.item as InventoryItem | undefined;
          if (outfitItem) {
            // Remove the outfit from leftInventory and place it in the result slot
            setLeftInventory(inv => inv.filter(i => String(i.name) !== String(outfitItem.name)));
            setOutfitResultSlot(outfitItem);
            setOutfitAssemblerSlots({});
          }
          break;
        }

        case 'newInventory:outfitDisassembleResult': {
          const slots = data?.slots as Record<string, InventoryItem> | undefined;
          if (slots) {
            // Remove the disassembled pieces from leftInventory and place them in assembler slots
            const slotNames = new Set(Object.values(slots).map(s => String(s.name)));
            setLeftInventory(inv => inv.filter(i => !slotNames.has(String(i.name))));
            setOutfitAssemblerSlots(slots);
            setOutfitResultSlot(null);
          }
          break;
        }

        case 'newInventory:setBackpackData':
          if (data) setBackpackData(data as BackpackData);
          break;

        case 'newInventory:setBagMode':
          if (data) {
            setBagMode({ enabled: !!data.enabled, clotheId: data.clotheId });
            if (data.enabled) setRightVisible(true);
          }
          break;

        case 'newInventory:setCraftProgress':
          if (data?.recipeId !== undefined) setCraftingId(data.recipeId);
          if (data?.progress !== undefined) setCraftProgress(data.progress);
          if (data?.done) { setCraftingId(null); setCraftProgress(0); }
          break;

        case 'newInventory:setSettings':
          if (Array.isArray(data?.settings)) setSettings(data.settings);
          break;

        case 'newInventory:setOptionsData':
          if (data) setOptionsData(data);
          break;

        case 'newInventory:setSocieties':
          if (Array.isArray(data?.societies)) setSocieties(data.societies);
          break;

        case 'newInventory:setKevlar':
          if (data?.equipped !== undefined) {
            setKevlarEquipped(!!data.equipped);
            setKevlarExtraId(data.equipped ? (data.extraIdentifier ?? null) : null);
          }
          break;

        case 'newInventory:updateKevlarDurability': {
          const { itemName, extraIdentifier, durability, maxDurability } = data || {};
          if (itemName) {
            setLeftInventory(prev => prev.map(it => {
              if (it.name !== itemName) return it;
              if (extraIdentifier != null && it.extra?.identifier != null && String(it.extra.identifier) !== String(extraIdentifier)) return it;
              return { ...it, metadata: { ...it.metadata, durability, maxDurability } };
            }));
          }
          break;
        }

        case 'newInventory:setLoading':
          if (data?.loading !== undefined) setIsLoading(data.loading);
          break;

        case 'newInventory:updatePreference':
          if (data?.id !== undefined && data?.enabled !== undefined) {
            setOptionsData(prev => {
              if (!prev) return prev;
              return {
                ...prev,
                preferences: prev.preferences.map(p =>
                  p.id === data.id ? { ...p, enabled: data.enabled } : p
                ),
              };
            });
          }
          break;

        case 'newInventory:updateBlip':
          if (data?.kvpName !== undefined && data?.enabled !== undefined) {
            setOptionsData(prev => {
              if (!prev) return prev;
              return {
                ...prev,
                blips: prev.blips.map(b =>
                  b.kvpName === data.kvpName ? { ...b, enabled: data.enabled } : b
                ),
              };
            });
          }
          break;

        case 'newInventory:updateWalkStyle':
          if (data?.name) {
            setOptionsData(prev => prev ? { ...prev, currentWalk: data.name } : prev);
          }
          break;

        /* newInventory:pedVisibility n'est plus traité : plus aucun fond n'est
           peint derrière le ped, il n'y a donc rien à masquer. */

        case 'newInventory:setMetabolism':
          if (data) setMetabolismData(data as MetabolismData);
          break;
      }
    };

    window.addEventListener('message', handleMessage);
    return () => window.removeEventListener('message', handleMessage);
  }, []);

  /* Filet de securite : le voile de chargement est leve par le Lua a la fin de
     l'equipement. Si ce chemin casse en route, l'inventaire resterait voile
     indefiniment — on le leve d'office passe un delai large. */
  useEffect(() => {
    if (!isLoading) return;
    const timer = setTimeout(() => setIsLoading(false), 5000);
    return () => clearTimeout(timer);
  }, [isLoading]);

  /* ---- Notification ---- */
  const showNotification = useCallback((text: string, time: number) => {
    if (notifTimerRef.current) clearTimeout(notifTimerRef.current);
    setNotification({ text, time });
    notifTimerRef.current = setTimeout(() => setNotification(null), time);
  }, []);

  /* ---- Close handler ---- */
  const handleClose = useCallback(() => {
    if (hiding) return;

    /* La disposition du coffre est écrite en différé : il faut la pousser
       avant la fermeture, sinon le Lua n'a plus de coffre ouvert à qui
       l'attribuer quand le minuteur se déclenche. */
    if (rightSlotSaveTimer.current) {
      clearTimeout(rightSlotSaveTimer.current);
      rightSlotSaveTimer.current = null;
    }
    if (pendingRightSlotLayout.current) {
      nuiCallback('newInventory:rightSlotsSave', { layout: pendingRightSlotLayout.current });
      pendingRightSlotLayout.current = null;
    }

    // Clear outfit assembler - items go to main inventory
    setOutfitAssemblerSlots(prev => {
      const items = Object.values(prev).filter(Boolean) as InventoryItem[];
      if (items.length > 0) setLeftInventory(inv => [...inv, ...items]);
      return {};
    });
    if (outfitResultSlot) {
      setLeftInventory(inv => [...inv, outfitResultSlot]);
      setOutfitResultSlot(null);
    }

    setHiding(true);
    setMounted(false);
    setTimeout(() => nuiCallback('inventory:destroyPreviewPed'), 120);
    setTimeout(() => {
      setHiding(false);
      onClose();
      nuiCallback('newInventory:close');
    }, 350);
  }, [onClose, hiding, outfitResultSlot]);

  /* ---- Key handler ---- */
  useEffect(() => {
    const handleKey = (e: KeyboardEvent) => {
      if (renameItem) {
        if (e.key === 'Escape') { setRenameItem(null); setRenameValue(''); }
        return;
      }
      if (quantityDialog) {
        if (e.key === 'Escape') { setQuantityDialog(null); setQuantityValue('1'); }
        return;
      }
      if (e.key === 'Escape' && visible && !hiding) handleClose();
      if (e.key === 'Tab' && visible && !hiding) handleClose();
      // if (e.key === 'Tab' && visible) e.preventDefault();
    };
    window.addEventListener('keydown', handleKey);
    return () => window.removeEventListener('keydown', handleKey);
  }, [visible, hiding, handleClose, renameItem, quantityDialog]);

  /* ---- Item actions ---- */
  const handleUse = useCallback((item: InventoryItem) => { nuiCallback('newInventory:useItem', { item }); setContextMenu(null); }, []);
  const handleGive = useCallback((item: InventoryItem) => { nuiCallback('newInventory:giveItem', { item }); setContextMenu(null); }, []);
  const handleDrop = useCallback((item: InventoryItem) => {
    setContextMenu(null);
    if ((item.count || 1) > 1 && (item.type === 'item' || item.type === 'account')) {
      const count = item.count || 1;
      setQuantityDialog({ item, from: 'left', to: 'drop', max: count });
      setQuantityValue(count.toString());
      setTimeout(() => quantityInputRef.current?.select(), 50);
    } else {
      nuiCallback('newInventory:dropItem', { item, count: item.count || 1 });
    }
  }, []);
  const handleRename = useCallback((item: InventoryItem) => {
    setContextMenu(null);
    setRenameItem(item);
    setRenameValue(item.metadata?.title || item.label || '');
    setTimeout(() => renameInputRef.current?.focus(), 50);
  }, []);
  const submitRename = useCallback(() => {
    if (!renameItem || !renameValue.trim()) return;
    nuiCallback('newInventory:renameItem', { item: renameItem, newName: renameValue.trim() });
    setRenameItem(null);
    setRenameValue('');
  }, [renameItem, renameValue]);

  /* ---- Smart max computation: caps quantity by available weight in target ---- */
  const computeTransferMax = useCallback((item: InventoryItem, from: string, to: string, defaultQty?: number): { max: number; targetFreeKg?: number } => {
    // Money has no weight cost
    const itemWeight = item.weight ?? 0;
    const itemCount = defaultQty ?? (item.count || 1);
    const moneyLike = item.type === 'account' || item.type === ('cash' as any) || item.type === ('dirtycash' as any);
    if (moneyLike || itemWeight <= 0) {
      return { max: itemCount };
    }

    // Destinations without weight constraint
    if (to === 'drop' || to === 'allitems' || to === 'give') {
      return { max: itemCount };
    }

    // Determine target free kg
    let targetFreeKg: number | undefined;
    if (to === 'left') {
      targetFreeKg = Math.max(0, leftMaxWeight - leftWeight);
    } else if (to === 'right') {
      if (rightMaxWeight > 0) targetFreeKg = Math.max(0, rightMaxWeight - rightWeight);
    } else if (to === 'backpack') {
      const bMax = backpackData?.maxWeight ?? 0;
      const bCur = backpackData?.weight ?? 0;
      if (bMax > 0) targetFreeKg = Math.max(0, bMax - bCur);
    }

    if (targetFreeKg === undefined) return { max: itemCount };
    const maxByWeight = Math.floor(targetFreeKg / itemWeight);
    return { max: Math.min(itemCount, Math.max(0, maxByWeight)), targetFreeKg };
  }, [leftWeight, leftMaxWeight, rightWeight, rightMaxWeight, backpackData]);

  /* ---- Quantity dialog handlers ---- */
  const openQuantityDialog = useCallback((item: InventoryItem, from: string, to: string, overrideDefault?: number, giveTargetId?: number) => {
    if (isBagItem(item)) {
      setQuantityDialog(null);
      setQuantityValue('1');
      return;
    }
    const itemCount = item.count || 1;
    const { max, targetFreeKg } = computeTransferMax(item, from, to);
    if (max <= 0) {
      // No space: show read-only "pas de place" dialog
      setQuantityDialog({ item, from, to, max: 0, targetFreeKg, noSpace: true, giveTargetId });
      setQuantityValue('0');
      return;
    }
    const defaultQty = overrideDefault !== undefined ? overrideDefault : Math.min(itemCount, max);
    setQuantityDialog({ item, from, to, max, targetFreeKg, giveTargetId });
    setQuantityValue(String(Math.max(1, Math.min(defaultQty, max))));
    setTimeout(() => quantityInputRef.current?.select(), 50);
  }, [computeTransferMax]);

  const submitQuantityTransfer = useCallback(() => {
    if (!quantityDialog || quantityDialog.noSpace) return;
    const qty = parseInt(quantityValue) || 0;
    const hardMax = Math.min(quantityDialog.item.count || 1, quantityDialog.max || (quantityDialog.item.count || 1));
    if (qty <= 0 || qty > hardMax) return;

    const { item, from, to } = quantityDialog;

    // Execute the transfer based on from/to
    if (from === 'backpack' && to === 'left') {
      if (item.type === 'weapon') {
        nuiCallback('newInventory:backpackRemoveWeapon', { weaponName: item.name });
      } else if (item.type === 'account' && (item.name === 'cash' || item.name === 'dirtycash')) {
        nuiCallback('newInventory:backpackTransferMoney', { moneyType: item.name, amount: qty, toBackpack: false });
      } else if (item.type === 'item' || item.type === 'accessory') {
        nuiCallback('newInventory:backpackRemoveItem', { itemName: item.name, count: qty, extra: item.extra });
      }
    } else if (from === 'left' && to === 'backpack') {
      if (item.type === 'weapon') {
        nuiCallback('newInventory:backpackAddWeapon', { weaponName: item.name });
      } else if (item.type === 'account' && (item.name === 'cash' || item.name === 'dirtycash')) {
        nuiCallback('newInventory:backpackTransferMoney', { moneyType: item.name, amount: qty, toBackpack: true });
      } else if (item.type === 'item' || item.type === 'accessory') {
        nuiCallback('newInventory:backpackAddItem', { itemName: item.name, count: qty, extra: item.extra });
      }
    } else if (bagMode.enabled && from === 'left' && to === 'right') {
      if (item.type === 'weapon') {
        nuiCallback('newInventory:backpackAddWeapon', { weaponName: item.name });
      } else if (item.type === 'account' && (item.name === 'cash' || item.name === 'dirtycash')) {
        nuiCallback('newInventory:backpackTransferMoney', { moneyType: item.name, amount: qty, toBackpack: true });
      } else if (item.type === 'item' || item.type === 'accessory') {
        nuiCallback('newInventory:backpackAddItem', { itemName: item.name, count: qty, extra: item.extra });
      }
    } else if (bagMode.enabled && from === 'right' && to === 'left') {
      if (item.type === 'weapon') {
        nuiCallback('newInventory:backpackRemoveWeapon', { weaponName: item.name });
      } else if (item.type === 'account' && (item.name === 'cash' || item.name === 'dirtycash')) {
        nuiCallback('newInventory:backpackTransferMoney', { moneyType: item.name, amount: qty, toBackpack: false });
      } else if (item.type === 'item' || item.type === 'accessory') {
        nuiCallback('newInventory:backpackRemoveItem', { itemName: item.name, count: qty, extra: item.extra });
      }
    } else if (from === 'allitems' && to === 'left') {
      nuiCallback('newInventory:allItemsTake', {
        itemName: item.name,
        itemType: item.type,
        count: qty,
      });
    } else if (from === 'left' && to === 'allitems') {
      nuiCallback('newInventory:allItemsDeposit', {
        itemName: item.name,
        itemType: item.type,
        count: qty,
      });
    } else if (to === 'give') {
      if (quantityDialog.giveTargetId !== undefined) {
        nuiCallback('newInventory:quickGive', { item, count: qty, targetId: quantityDialog.giveTargetId });
      }
    } else if (to === 'drop') {
      nuiCallback('newInventory:dropItem', { item: { ...item, count: qty }, count: qty });
    } else if (to === 'right' || to === 'left') {
      nuiCallback('newInventory:changeSlot', { item: { ...item, count: qty }, target: to === 'right' ? 'inventoryRight' : 'inventoryLeft' });
    }

    setQuantityDialog(null);
    setQuantityValue('1');
  }, [quantityDialog, quantityValue, bagMode]);

  /* ---- Bag handlers ---- */
  const handleOpenBag = useCallback((item: InventoryItem) => {
    if (!isBagItem(item)) return;
    setContextMenu(null);
    nuiCallback('newInventory:openBagAsStorage', { clotheId: item.name, bagName: item.label || 'Sac' });
  }, []);

  const handleCloseBag = useCallback(() => {
    nuiCallback('newInventory:closeBagStorage');
    setBagMode({ enabled: false });
    setRightVisible(false);
  }, []);

  const fetchBagPreview = useCallback(async (item: InventoryItem) => {
    if (!isBagItem(item)) return;
    const key = String(item.name);
    if (fetchedBagKeys.current.has(key)) return;
    fetchedBagKeys.current.add(key);
    const resp = await nuiCallback('newInventory:backpackPreview', { clotheId: item.name });
    if (resp?.success && resp.preview) {
      setBagPreviews(prev => ({ ...prev, [key]: resp.preview }));
    }
  }, []);

  // Auto-fetch bag previews for all bag items when inventory loads
  useEffect(() => {
    leftInventory.filter(isBagItem).forEach(bag => fetchBagPreview(bag));
  }, [leftInventory, fetchBagPreview]);

  /* ---- Outfit assembler handlers ---- */
  const handleOutfitSlotDrop = useCallback((slotType: string, item: InventoryItem) => {
    if (item.type !== 'accessory' || item.type2 === 'outfit') return;
    if (item.type2 !== slotType) return;
    setOutfitAssemblerSlots(prev => {
      const existing = prev[slotType];
      if (existing) {
        setLeftInventory(inv => [...inv, existing]);
      }
      return { ...prev, [slotType]: item };
    });
    setLeftInventory(inv => inv.filter(i => i !== item));
  }, []);

  const handleOutfitResultDrop = useCallback((item: InventoryItem) => {
    if (item.type !== 'accessory' || item.type2 !== 'outfit') return;
    setOutfitResultSlot(prev => {
      if (prev) {
        setLeftInventory(inv => [...inv, prev]);
      }
      return item;
    });
    setLeftInventory(inv => inv.filter(i => i !== item));
  }, []);

  const handleOutfitSlotClear = useCallback((slotType: string) => {
    setOutfitAssemblerSlots(prev => {
      const item = prev[slotType];
      if (item) setLeftInventory(inv => [...inv, item]);
      const next = { ...prev };
      delete next[slotType];
      return next;
    });
  }, []);

  const handleOutfitResultClear = useCallback(() => {
    setOutfitResultSlot(prev => {
      if (prev) setLeftInventory(inv => [...inv, prev]);
      return null;
    });
  }, []);

  const clearOutfitAssembler = useCallback(() => {
    setOutfitAssemblerSlots(prev => {
      const items = Object.values(prev).filter(Boolean) as InventoryItem[];
      if (items.length > 0) setLeftInventory(inv => [...inv, ...items]);
      return {};
    });
    setOutfitResultSlot(prev => {
      if (prev) setLeftInventory(inv => [...inv, prev]);
      return null;
    });
  }, []);

  const handleOutfitAssemble = useCallback(() => {
    const pieces: Record<string, number> = {};
    for (const [type, item] of Object.entries(outfitAssemblerSlots)) {
      if (item) pieces[type] = typeof item.name === 'number' ? item.name : parseInt(item.name) || 0;
    }
    if (Object.keys(pieces).length < 2) return;
    nuiCallback('newInventory:outfitCreate', { pieces });
    setOutfitAssemblerSlots({});
  }, [outfitAssemblerSlots]);

  const handleOutfitDisassemble = useCallback(() => {
    if (!outfitResultSlot) return;
    const outfitId = outfitResultSlot.name;
    nuiCallback('newInventory:outfitDisassemble', { outfitId });
    setOutfitResultSlot(null);
  }, [outfitResultSlot]);

  /* ---- Slot layout ----
     La grille et la barre d'utilisation partagent une seule disposition : les
     cases d'utilisation occupent la plage d'index réservée qui commence à
     HOTBAR_SLOT_BASE. Un item posé dans une case d'utilisation quitte donc la
     grille — il n'est jamais affiché deux fois. */
  const { leftSlots, hotbarItems } = useMemo(() => {
    const hotbar: (InventoryItem | null)[] = new Array(HOTBAR_SLOTS).fill(null);
    const rest: InventoryItem[] = [];

    for (const item of leftInventory) {
      const idx = slotLayout[getItemSlotKey(item)];
      const h = typeof idx === 'number' ? idx - HOTBAR_SLOT_BASE : -1;
      if (h >= 0 && h < HOTBAR_SLOTS && hotbar[h] === null) hotbar[h] = item;
      else rest.push(item);
    }

    return { leftSlots: buildSlotItems(rest, slotLayout, maxSlots), hotbarItems: hotbar };
  }, [leftInventory, slotLayout, maxSlots]);

  /** Index de slot d'un item, dans l'espace commun grille + barre d'utilisation */
  const slotIndexOf = useCallback((item: InventoryItem) => {
    const h = hotbarItems.indexOf(item);
    if (h !== -1) return HOTBAR_SLOT_BASE + h;
    return leftSlots.indexOf(item);
  }, [leftSlots, hotbarItems]);

  const slotOccupant = useCallback((index: number) => {
    if (index >= HOTBAR_SLOT_BASE) return hotbarItems[index - HOTBAR_SLOT_BASE] || null;
    return leftSlots[index] || null;
  }, [leftSlots, hotbarItems]);

  /* ---- Barre d'utilisation (modèle ox) ----
     Les touches 1-N ne pointent pas vers une copie de l'item : elles suivent
     les HOTBAR_SLOTS cases placées sous la grille. Dès que leur contenu
     change, on réaligne les binds côté Lua. */
  const syncedHotbar = useRef<(string | null)[]>([]);
  useEffect(() => {
    /* Tant que l'inventaire n'est pas arrivé, tout paraît vide : on ne veut pas
       purger les binds sur cet état transitoire. */
    if (!visible || leftInventory.length === 0) return;
    for (let i = 0; i < LEGACY_HOTBAR_SLOTS; i++) {
      const item = i < HOTBAR_SLOTS ? hotbarItems[i] : null;
      /* Seuls l'arme et l'item consommable sont utilisables par une touche ;
         un vêtement ou de l'argent dans une case libère simplement le bind. */
      const usable = item && (item.type === 'weapon' || item.type === 'item') ? item : null;
      const key = usable ? `${usable.type}:${usable.name}` : null;
      if (syncedHotbar.current[i] === key) continue;
      syncedHotbar.current[i] = key;
      if (usable) nuiCallback('newInventory:shortcutSet', { item: usable, slot: i + 1 });
      else nuiCallback('newInventory:shortcutRemove', { slot: i + 1 });
    }
  }, [hotbarItems, leftInventory, visible]);

  /* Une réouverture doit repousser les binds même si rien n'a bougé entre-temps
     (le Lua peut avoir été rechargé). */
  useEffect(() => {
    if (!visible) syncedHotbar.current = [];
  }, [visible]);

  /** Applique une nouvelle disposition et l'envoie au serveur (DB, par
   *  personnage). L'envoi est différé pour regrouper un réarrangement rapide
   *  en une seule écriture. */
  const applySlotLayout = useCallback((next: Record<string, number>) => {
    /* La disposition retient aussi les items sortis de l'inventaire pour qu'ils
       retrouvent leur case au retour. On l'élague seulement si elle enfle. */
    let layout = next;
    if (Object.keys(next).length > SLOT_LAYOUT_MAX_ENTRIES) {
      const alive = new Set(leftInventory.map(getItemSlotKey));
      layout = Object.fromEntries(Object.entries(next).filter(([key]) => alive.has(key)));
    }

    setSlotLayout(layout);

    pendingSlotLayout.current = layout;
    if (slotSaveTimer.current) clearTimeout(slotSaveTimer.current);
    slotSaveTimer.current = setTimeout(() => {
      slotSaveTimer.current = null;
      pendingSlotLayout.current = null;
      nuiCallback('newInventory:slotsSave', { layout });
    }, 400);
  }, [leftInventory]);

  // Fermer l'inventaire juste après un déplacement ne doit pas perdre la
  // sauvegarde en attente : on l'envoie tout de suite au démontage.
  useEffect(() => () => {
    if (slotSaveTimer.current) clearTimeout(slotSaveTimer.current);
    if (pendingSlotLayout.current) {
      nuiCallback('newInventory:slotsSave', { layout: pendingSlotLayout.current });
      pendingSlotLayout.current = null;
    }
  }, []);

  /** Déplace un item vers `toIndex`. Si le slot est occupé, les deux items
   *  échangent leur place ; sinon l'item prend simplement le slot libre.
   *  `toIndex` couvre la grille et les cases d'utilisation (HOTBAR_SLOT_BASE+). */
  const moveItemToSlot = useCallback((item: InventoryItem, toIndex: number) => {
    const fromIndex = slotIndexOf(item);
    if (fromIndex === -1 || fromIndex === toIndex) return;
    const occupant = slotOccupant(toIndex);

    const next = { ...slotLayout, [getItemSlotKey(item)]: toIndex };
    if (occupant) next[getItemSlotKey(occupant)] = fromIndex;
    applySlotLayout(next);
  }, [slotIndexOf, slotOccupant, slotLayout, applySlotLayout]);

  /* ---- Disposition du coffre ---- */
  const rightSlots = useMemo(
    () => buildSlotItems(rightInventory, rightSlotLayout, rightMaxSlots),
    [rightInventory, rightSlotLayout, rightMaxSlots],
  );

  /** Même écriture différée que pour l'inventaire joueur ; la disposition part
   *  au serveur avec le cacheKey du coffre ouvert (résolu côté Lua). */
  const applyRightSlotLayout = useCallback((next: Record<string, number>) => {
    let layout = next;
    if (Object.keys(next).length > SLOT_LAYOUT_MAX_ENTRIES) {
      const alive = new Set(rightInventory.map(getItemSlotKey));
      layout = Object.fromEntries(Object.entries(next).filter(([key]) => alive.has(key)));
    }

    setRightSlotLayout(layout);

    pendingRightSlotLayout.current = layout;
    if (rightSlotSaveTimer.current) clearTimeout(rightSlotSaveTimer.current);
    rightSlotSaveTimer.current = setTimeout(() => {
      rightSlotSaveTimer.current = null;
      pendingRightSlotLayout.current = null;
      nuiCallback('newInventory:rightSlotsSave', { layout });
    }, 400);
  }, [rightInventory]);

  useEffect(() => () => {
    if (rightSlotSaveTimer.current) clearTimeout(rightSlotSaveTimer.current);
    if (pendingRightSlotLayout.current) {
      nuiCallback('newInventory:rightSlotsSave', { layout: pendingRightSlotLayout.current });
      pendingRightSlotLayout.current = null;
    }
  }, []);

  const moveRightItemToSlot = useCallback((item: InventoryItem, toIndex: number) => {
    const fromIndex = rightSlots.indexOf(item);
    if (fromIndex === -1 || fromIndex === toIndex) return;
    const occupant = rightSlots[toIndex] || null;

    const next = { ...rightSlotLayout, [getItemSlotKey(item)]: toIndex };
    if (occupant) next[getItemSlotKey(occupant)] = fromIndex;
    applyRightSlotLayout(next);
  }, [rightSlots, rightSlotLayout, applyRightSlotLayout]);

  /** Bascule un vêtement entre la grille et sa case d'équipement sans attendre
   *  le Lua. Celui-ci confirme derrière (setAccessory + setLeft) ; sans ce
   *  déplacement immédiat, l'échange n'apparaissait qu'au bout de la
   *  reconstruction complète de l'inventaire — c'est ce délai qu'on voyait. */
  const equipLocally = useCallback((slotKey: string, item: InventoryItem | null) => {
    const previous = accessoriesRef.current[slotKey] || null;
    if (previous === item) return;

    setAccessories(prev => ({ ...prev, [slotKey]: item }));
    setLeftInventory(inv => {
      let next = item ? inv.filter(i => i !== item) : inv;
      /* Le vêtement qui quitte la case retourne dans la grille : il reprend
         sa place mémorisée, la disposition ayant gardé son entrée. */
      if (previous && !next.includes(previous)) next = [...next, previous];
      return next;
    });
  }, []);

  /* ---- Drag handlers ---- */
  const handleMouseDown = useCallback((e: React.MouseEvent, item: InventoryItem, source: string) => {
    if (e.button === 2) return;
    e.preventDefault();
    setDragItem(item);
    setDragSource(source);
    setDragPos({ x: e.clientX, y: e.clientY });
    setIsDragging(true);
    setContextMenu(null);
    soundManager.play('pickup');
  }, []);

  useEffect(() => {
    if (!isDragging) return;
    const handleMouseMove = (e: MouseEvent) => setDragPos({ x: e.clientX, y: e.clientY });
    const handleMouseUp = () => {
      if (dragItem && dropTarget && dropTarget !== dragSource) {
        handleDropAction(dragItem, dragSource!, dropTarget);
        soundManager.play('drop');
      }
      setIsDragging(false);
      setDragItem(null);
      setDragSource(null);
      setDropTarget(null);
    };
    window.addEventListener('mousemove', handleMouseMove);
    window.addEventListener('mouseup', handleMouseUp);
    return () => {
      window.removeEventListener('mousemove', handleMouseMove);
      window.removeEventListener('mouseup', handleMouseUp);
    };
  }, [isDragging, dragItem, dragSource, dropTarget]);

  const handleDropAction = useCallback((item: InventoryItem, from: string, rawTo: string) => {
    /* Les cases de la grille à slots s'annoncent comme `left#3` : on isole
       l'index puis on repasse sur l'id de panneau attendu par le reste. */
    const hash = rawTo.indexOf('#');
    const slotIndex = hash === -1 ? null : parseInt(rawTo.slice(hash + 1), 10);
    const to = hash === -1 ? rawTo : rawTo.slice(0, hash);

    // Réorganisation libre à l'intérieur de l'inventaire joueur
    if (from === 'left' && to === 'left') {
      if (slotIndex !== null && !Number.isNaN(slotIndex)) moveItemToSlot(item, slotIndex);
      return;
    }

    /* Réorganisation libre à l'intérieur du coffre : ses cases ont elles aussi
       une disposition, propre au coffre et partagée par ceux qui l'ouvrent. */
    if (from === 'right' && to === 'right') {
      if (slotIndex !== null && !Number.isNaN(slotIndex)) moveRightItemToSlot(item, slotIndex);
      return;
    }

    /* Item venu d'un autre panneau lâché sur un slot précis : on réserve la
       place, sauf s'il rejoint un stack déjà présent (il garde alors sa case). */
    if (to === 'left' && slotIndex !== null && !Number.isNaN(slotIndex)) {
      const key = getItemSlotKey(item);
      if (!leftInventory.some(i => getItemSlotKey(i) === key)) {
        applySlotLayout({ ...slotLayout, [key]: slotIndex });
      }
    }
    if (to === 'right' && slotIndex !== null && !Number.isNaN(slotIndex)) {
      const key = getItemSlotKey(item);
      if (!rightInventory.some(i => getItemSlotKey(i) === key)) {
        applyRightSlotLayout({ ...rightSlotLayout, [key]: slotIndex });
      }
    }

    /* Don rapide : l'item lâché sur le ped du joueur d'à côté part chez lui.
       Un lot demande d'abord la quantité, comme un transfert de coffre. */
    if (to.startsWith('give-player-')) {
      const targetId = parseInt(to.slice('give-player-'.length), 10);
      if (Number.isNaN(targetId) || from !== 'left') return;
      if (!nearbyPlayers.some(p => p.serverId === targetId)) return;
      /* L'argent arrive du Lua avec le type `cash`/`dirtycash` : sans lui, un
         glisser donnerait tout le magot d'un coup. */
      const kind = item.type as string;
      const stackable = kind === 'item' || kind === 'account' || kind === 'cash' || kind === 'dirtycash';
      if ((item.count || 1) > 1 && stackable) {
        openQuantityDialog(item, from, 'give', undefined, targetId);
      } else {
        nuiCallback('newInventory:quickGive', { item, count: item.count || 1, targetId });
      }
      return;
    }

    // Action buttons
    if (to.startsWith('action-')) {
      const action = to.replace('action-', '');
      if (action === 'use') {
        handleUse(item);
      } else if (action === 'rename') {
        handleRename(item);
      } else if (action === 'give') {
        handleGive(item);
      } else if (action === 'drop') {
        handleDrop(item);
      }
      return;
    }

    // Drag FROM outfit-slot → left: return clothing to inventory
    if (from.startsWith('outfit-slot-') && to === 'left') {
      const slotType = from.replace('outfit-slot-', '');
      handleOutfitSlotClear(slotType);
      return;
    }
    // Drag FROM outfit-result → left: return outfit to inventory
    if (from === 'outfit-result' && to === 'left') {
      handleOutfitResultClear();
      return;
    }

    // Outfit assembler slots: drop INTO slot
    if (to.startsWith('outfit-slot-')) {
      const slotType = to.replace('outfit-slot-', '');
      // If dragging from another outfit slot, move between slots
      if (from.startsWith('outfit-slot-')) {
        const fromSlot = from.replace('outfit-slot-', '');
        if (fromSlot === slotType) return;
        // Can only move if the item type matches the target slot
        if (item.type2 !== slotType) return;
        setOutfitAssemblerSlots(prev => {
          const next = { ...prev };
          delete next[fromSlot];
          const existing = next[slotType];
          if (existing) setLeftInventory(inv => [...inv, existing]);
          next[slotType] = item;
          return next;
        });
      } else {
        handleOutfitSlotDrop(slotType, item);
      }
      return;
    }
    // Drop INTO outfit-result
    if (to === 'outfit-result') {
      handleOutfitResultDrop(item);
      return;
    }

    /* Case tenue : `useItem` fait office de bascule côté Lua (équipe la tenue,
       ou la retire si c'est déjà celle qui est portée). À traiter avant la
       branche `equip-` générique, qui mappe type2 → slot et ne connaît pas
       « outfit ». */
    if (to === 'equip-outfit') {
      if (item.type === 'accessory' && item.type2 === 'outfit') {
        equipLocally('outfit', item);
        nuiCallback('newInventory:useItem', { item, count: 1 });
      }
      return;
    }
    if (to === 'equip-gillet' && item.type === 'item' && KEVLAR_ITEM_NAMES.has(item.name)) {
      nuiCallback('newInventory:useItem', { item, count: 1 });
      return;
    }
    if (to.startsWith('equip-') && item.type === 'accessory') {
      const slotKey = to.replace('equip-', '');
      const slotDataKey = getAccessoryDataKey(slotKey);
      const itemDataKey = normalizeToDataKey(item.type2 || '');
      const itemSlotKey = getAccessorySlotKey(itemDataKey);
      if (itemSlotKey === slotKey || itemDataKey === slotDataKey) {
        equipLocally(slotKey, item);
        nuiCallback('newInventory:equipAccessory', { item, type: item.type2 || itemSlotKey });
      }
      return;
    }
    if (to === 'character') {
      if (item.type === 'accessory') {
        if (item.type2 === 'outfit') {
          equipLocally('outfit', item);
          nuiCallback('newInventory:useItem', { item, count: 1 });
        } else {
          equipLocally(getAccessorySlotKey(normalizeToDataKey(item.type2 || '')), item);
          nuiCallback('newInventory:equipAccessory', { item, type: item.type2 || '' });
        }
      } else {
        nuiCallback('newInventory:changeSlot', { item });
      }
      return;
    }
    // Sortir la tenue de sa case = la retirer (même bascule que le double-clic)
    if (from === 'equip-outfit' && (to === 'left' || to === 'right')) {
      equipLocally('outfit', null);
      nuiCallback('newInventory:useItem', { item, count: 1 });
      return;
    }
    // Drag FROM equip → left/right: remove accessory (or kevlar unequip for gillet slot)
    if (from.startsWith('equip-') && (to === 'left' || to === 'right') && item.type === 'accessory') {
      if (from === 'equip-gillet' && kevlarEquipped) {
        nuiCallback('newInventory:kevlarUnequip');
      } else {
        equipLocally(from.replace('equip-', ''), null);
        nuiCallback('newInventory:removeAccessory', { type: item.type2 || '', item: null });
      }
      /* Sans ce retour, le lâcher retombait sur `changeSlot` plus bas, qui
         rééquipe l'accessoire aussitôt retiré — un aller-retour que seul le
         délai anti-spam du Lua rendait inoffensif. */
      return;
    }
    // Admin: drag from allitems → left = spawn item to player inventory
    if (from === 'allitems' && to === 'left') {
      if (item.type === 'weapon') {
        nuiCallback('newInventory:allItemsTake', { itemName: item.name, itemType: 'weapon', count: 1 });
      } else {
        // Use smart max so we never exceed player weight capacity
        openQuantityDialog(item, from, to, item.type === 'account' ? 1000 : 1);
      }
      return;
    }
    // Admin: drag from left → allitems = destroy item
    if (from === 'left' && to === 'allitems') {
      if (item.type === 'weapon') {
        nuiCallback('newInventory:allItemsDeposit', { itemName: item.name, itemType: 'weapon', count: 1 });
      } else if ((item.count || 1) > 1) {
        openQuantityDialog(item, from, to);
      } else {
        nuiCallback('newInventory:allItemsDeposit', { itemName: item.name, itemType: item.type, count: item.count || 1 });
      }
      return;
    }

    // HubPanel Backpack tab: drag from backpack → left = remove from bag
    if (from === 'backpack' && to === 'left') {
      if (item.type === 'weapon') {
        nuiCallback('newInventory:backpackRemoveWeapon', { weaponName: item.name });
      } else if ((item.count || 1) > 1) {
        // Open quantity dialog for stackable items
        openQuantityDialog(item, from, to);
      } else {
        // Direct transfer for single items
        if (item.type === 'account' && (item.name === 'cash' || item.name === 'dirtycash')) {
          nuiCallback('newInventory:backpackTransferMoney', { moneyType: item.name, amount: item.count, toBackpack: false });
        } else if (item.type === 'item' || item.type === 'accessory') {
          nuiCallback('newInventory:backpackRemoveItem', { itemName: item.name, count: item.count, extra: item.extra });
        }
      }
      return;
    }

    // HubPanel Backpack tab: drag from left → backpack = add to bag
    if (from === 'left' && to === 'backpack') {
      // Block bag in bag
      if (isBagItem(item)) return;

      if (item.type === 'weapon') {
        nuiCallback('newInventory:backpackAddWeapon', { weaponName: item.name });
      } else if ((item.count || 1) > 1) {
        // Open quantity dialog for stackable items
        openQuantityDialog(item, from, to);
      } else {
        // Direct transfer for single items
        if (item.type === 'account' && (item.name === 'cash' || item.name === 'dirtycash')) {
          nuiCallback('newInventory:backpackTransferMoney', { moneyType: item.name, amount: item.count, toBackpack: true });
        } else if (item.type === 'item' || item.type === 'accessory') {
          nuiCallback('newInventory:backpackAddItem', { itemName: item.name, count: item.count, extra: item.extra });
        }
      }
      return;
    }

    // Bag mode: drop from left → right = add to bag, right → left = remove from bag
    if (bagMode.enabled && bagMode.clotheId) {
      // Block bag in bag
      if (isBagItem(item) && to === 'right') return;

      if (from === 'left' && to === 'right') {
        if (item.type === 'weapon') {
          nuiCallback('newInventory:backpackAddWeapon', { weaponName: item.name });
        } else if ((item.count || 1) > 1) {
          openQuantityDialog(item, from, to);
        } else {
          if (item.type === 'account' && (item.name === 'cash' || item.name === 'dirtycash')) {
            nuiCallback('newInventory:backpackTransferMoney', { moneyType: item.name, amount: item.count, toBackpack: true });
          } else if (item.type === 'item' || item.type === 'accessory') {
            nuiCallback('newInventory:backpackAddItem', { itemName: item.name, count: item.count, extra: item.extra });
          }
        }
        return;
      }
      if (from === 'right' && to === 'left') {
        if (item.type === 'weapon') {
          nuiCallback('newInventory:backpackRemoveWeapon', { weaponName: item.name });
        } else if ((item.count || 1) > 1) {
          openQuantityDialog(item, from, to);
        } else {
          if (item.type === 'account' && (item.name === 'cash' || item.name === 'dirtycash')) {
            nuiCallback('newInventory:backpackTransferMoney', { moneyType: item.name, amount: item.count, toBackpack: false });
          } else if (item.type === 'item' || item.type === 'accessory') {
            nuiCallback('newInventory:backpackRemoveItem', { itemName: item.name, count: item.count, extra: item.extra });
          }
        }
        return;
      }
    }

    if (to === 'right' || to === 'left') {
      if ((item.count || 1) > 1 && (item.type === 'item' || item.type === 'account')) {
        openQuantityDialog(item, from, to);
      } else {
        nuiCallback('newInventory:changeSlot', { item, target: to === 'right' ? 'inventoryRight' : 'inventoryLeft' });
      }
    }
  }, [bagMode, openQuantityDialog, moveItemToSlot, leftInventory, slotLayout, applySlotLayout,
      moveRightItemToSlot, rightInventory, rightSlotLayout, applyRightSlotLayout, nearbyPlayers,
      kevlarEquipped]);

  /* ---- Context menu ---- */
  const handleContextMenu = useCallback((e: React.MouseEvent, item: InventoryItem) => {
    e.preventDefault();
    e.stopPropagation();
    setContextMenu({ item, x: e.clientX, y: e.clientY });
  }, []);

  useEffect(() => {
    if (!contextMenu) return;
    const handler = () => setContextMenu(null);
    window.addEventListener('click', handler);
    return () => window.removeEventListener('click', handler);
  }, [contextMenu]);

  /* ---- Settings handler ---- */
  const handleSettingChange = useCallback((id: string, value: any) => {
    setSettings(prev => prev.map(s => s.id === id ? { ...s, value } : s));
    nuiCallback('newInventory:settingChange', { id, value });
  }, []);

  /* ---- Render guard ---- */
  if (!visible && !hiding) return null;

  /* ---- Compute overlay class ---- */
  /* Dès le premier rendu visible, l'overlay porte .ni-showing : les panneaux
     partent de leur position de départ au lieu d'apparaître une image à leur
     place finale. .ni-showing tombe à la fin de l'entrée (entered). */
  const overlayClass = hiding
    ? 'ni-hiding'
    : mounted && entered
      ? 'ni-visible'
      : mounted
        ? 'ni-showing ni-visible'
        : 'ni-showing';

  return (
    <div
      className={`ni-overlay ni-v3 ${overlayClass} ni-has-hub ${rightVisible ? 'ni-chest-open' : ''}`}
      style={niAccentVars as React.CSSProperties}
    >
      {SHOW_DEBUG_GRID && <div className="ni-debug-grid" />}
      {/* Left Panel — Player inventory */}
      <LeftPanel
        inventory={leftInventory}
        title={leftTitle}
        weight={leftWeight}
        maxWeight={leftMaxWeight}
        searchTerm={searchTerm}
        activeFilter={activeFilter}
        playerSex={playerSex}
        failedImages={failedImages}
        isDragging={isDragging}
        dragItem={dragItem}
        dragSource={dragSource}
        dropTarget={dropTarget}
        bagInfo={bagInfo}
        bagPreviews={bagPreviews}
        equippedBagId={equippedBagId}
        onSearchChange={setSearchTerm}
        onFilterChange={setActiveFilter}
        onMouseDown={handleMouseDown}
        onContextMenu={handleContextMenu}
        onDropTargetChange={setDropTarget}
        onOpenBag={handleOpenBag}
        onFetchBagPreview={fetchBagPreview}
        hideWeight={hideWeight}
        serverIcon={serverIcon}
        serverName={serverName}
        maxSlots={maxSlots}
        slotItems={leftSlots}
      />

      {/* Center Panel — Equipment */}
      <CenterPanel
        accessories={accessories}
        playerSex={playerSex}
        failedImages={failedImages}
        isDragging={isDragging}
        dragItem={dragItem}
        dragSource={dragSource}
        dropTarget={dropTarget}
        onMouseDown={handleMouseDown}
        onContextMenu={handleContextMenu}
        onDropTargetChange={setDropTarget}
        onLocalUnequip={(slotKey) => equipLocally(slotKey, null)}
        hotbarItems={hotbarItems}
        hotbarBase={HOTBAR_SLOT_BASE}
        hideWeight={hideWeight}
      />

      {/* Hub — troisième bloc : coffre, accueil, sac, entreprises, craft,
          options. Le coffre ouvert et le don rapide y sont des onglets. */}
      <HubPanel
        serverIcon={serverIcon}
        serverName={serverName}
        playerName={playerName}
        playerId={playerId}
        playerUniqueId={playerUniqueId}
        playerJob={playerJob}
        playerMoney={playerMoney}
        playerDirtyMoney={playerDirtyMoney}
        playerBank={playerBank}
        craftRecipes={craftRecipes}
        craftingId={craftingId}
        craftProgress={craftProgress}
        craftTableId={craftTableId}
        craftTableBased={craftTableBased}
        settings={settings}
        onSettingChange={handleSettingChange}
        optionsData={optionsData}
        societies={societies}
        outfitData={outfitData}
        backpackData={backpackData}
        leftInventory={leftInventory}
        playerSex={playerSex}
        failedImages={failedImages}
        isDragging={isDragging}
        dragItem={dragItem}
        dragSource={dragSource}
        dropTarget={dropTarget}
        onDropTargetChange={setDropTarget}
        onMouseDown={handleMouseDown}
        onContextMenu={handleContextMenu}
        isFounder={isFounder}
        onOutfitSlotDrop={handleOutfitSlotDrop}
        onOutfitResultDrop={handleOutfitResultDrop}
        outfitAssemblerSlots={outfitAssemblerSlots}
        outfitResultSlot={outfitResultSlot}
        onOutfitSlotClear={handleOutfitSlotClear}
        onOutfitResultClear={handleOutfitResultClear}
        onOutfitAssemble={handleOutfitAssemble}
        onOutfitDisassemble={handleOutfitDisassemble}
        hideWeight={hideWeight}
        onHideWeightChange={setHideWeight}
        chestVisible={rightVisible}
        chestInventory={rightInventory}
        chestTitle={rightTitle}
        chestWeight={rightWeight}
        chestMaxWeight={rightMaxWeight}
        bagMode={bagMode.enabled}
        onCloseBag={handleCloseBag}
        metabolismData={metabolismData}
        chestNode={rightVisible ? (
          <RightPanel
            inventory={rightInventory}
            slotItems={rightSlots}
            title={rightTitle}
            weight={rightWeight}
            maxWeight={rightMaxWeight}
            maxSlots={rightMaxSlots}
            playerSex={playerSex}
            failedImages={failedImages}
            isDragging={isDragging}
            dragItem={dragItem}
            dragSource={dragSource}
            dropTarget={dropTarget}
            onMouseDown={handleMouseDown}
            onContextMenu={handleContextMenu}
            onDropTargetChange={setDropTarget}
            hideWeight={hideWeight}
            bagMode={bagMode.enabled}
            onCloseBag={handleCloseBag}
          />
        ) : null}
        giveNode={!rightVisible && nearbyPlayers.length > 0 ? (
          <GivePanel
            players={nearbyPlayers}
            isDragging={isDragging}
            dropTarget={dropTarget}
            onDropTargetChange={setDropTarget}
          />
        ) : null}
        giveCount={rightVisible ? 0 : nearbyPlayers.length}
      />

      {/* Drag Ghost */}
      {isDragging && dragItem && (
        <div className="ni-drag-ghost" style={{ left: dragPos.x, top: dragPos.y }}>
          <img
            src={getItemImageSrc(dragItem, playerSex, failedImages.current)}
            alt={dragItem.label}
            onError={(e) => handleImgError(e, dragItem, failedImages.current)}
            draggable={false}
          />
        </div>
      )}

      {/* Context Menu */}
      {contextMenu && (
        <ContextMenu
          item={contextMenu.item}
          x={contextMenu.x}
          y={contextMenu.y}
          playerSex={playerSex}
          failedImages={failedImages}
          onUse={handleUse}
          onGive={handleGive}
          onDrop={handleDrop}
          onRename={handleRename}
          onOpenBag={handleOpenBag}
          kevlarExtraId={kevlarExtraId}
          onKevlarUnequip={() => { nuiCallback('newInventory:kevlarUnequip'); setContextMenu(null); }}
        />
      )}

      {/* Rename Modal */}
      {renameItem && (() => {
        const close = () => { setRenameItem(null); setRenameValue(''); };
        return (
        <div className="ni-rename-overlay" onClick={close}>
          <div className="ni-rename-modal" onClick={(e) => e.stopPropagation()}>
            <ModalHeader item={renameItem} playerSex={playerSex} failedImages={failedImages} eyebrow="Renommer" onClose={close} />
            <div className="ni-rename-body">
              <label className="ni-rename-field">
                <span className="ni-rename-label">
                  Nouveau nom
                  <span className="ni-rename-count">{renameValue.length} / 40</span>
                </span>
                <input
                  ref={renameInputRef}
                  className="ni-rename-input"
                  type="text"
                  value={renameValue}
                  onChange={(e) => setRenameValue(e.target.value)}
                  onKeyDown={(e) => { if (e.key === 'Enter') submitRename(); }}
                  placeholder="Nouveau nom..."
                  maxLength={40}
                />
              </label>
            </div>
            <div className="ni-rename-actions">
              <button className="ni-rename-cancel" onClick={close}>Annuler</button>
              <button className="ni-rename-confirm" onClick={submitRename}><Icon name="check" size={14} /> Confirmer</button>
            </div>
          </div>
        </div>
        );
      })()}

      {/* Quantity Dialog */}
      {quantityDialog && (() => {
        const q = quantityDialog;
        const itemWeight = q.item.weight ?? 0;
        const hardMax = Math.min(q.item.count || 1, q.max || (q.item.count || 1));
        const qty = parseInt(quantityValue) || 0;
        const qtyKg = itemWeight > 0 ? qty * itemWeight : 0;
        const close = () => { setQuantityDialog(null); setQuantityValue('1'); };
        return (
          <div className="ni-rename-overlay" onClick={close}>
            <div className="ni-rename-modal" onClick={(e) => e.stopPropagation()}>
              <ModalHeader item={q.item} playerSex={playerSex} failedImages={failedImages} eyebrow={q.noSpace ? 'Pas de place disponible' : 'Quantité'} onClose={close} />

              {q.noSpace ? (
                <>
                  <div className="ni-rename-body">
                    <div className="ni-quantity-nospace">
                      <div className="ni-quantity-info-row"><span>Poids de l'item</span><b>{itemWeight.toFixed(1)} kg</b></div>
                      <div className="ni-quantity-info-row"><span>Place libre</span><b>{(q.targetFreeKg ?? 0).toFixed(1)} kg</b></div>
                      <div className="ni-quantity-nospace-msg">Impossible de transférer cet item : destination pleine.</div>
                    </div>
                  </div>
                  <div className="ni-rename-actions">
                    <button className="ni-rename-cancel" onClick={close}>Fermer</button>
                  </div>
                </>
              ) : (
                <>
                  <div className="ni-rename-body">
                  <label className="ni-rename-field">
                    <span className="ni-rename-label">
                      Quantité
                      <button type="button" className="ni-rename-max" onClick={() => setQuantityValue(String(hardMax))}>Max</button>
                    </span>
                    <input
                      ref={quantityInputRef}
                      className="ni-rename-input"
                      type="number"
                      min="1"
                      max={hardMax}
                      value={quantityValue}
                      onChange={(e) => setQuantityValue(e.target.value)}
                      onKeyDown={(e) => { if (e.key === 'Enter') submitQuantityTransfer(); }}
                      placeholder="Quantité..."
                    />
                  </label>
                  <div className="ni-quantity-info">
                    <div className="ni-quantity-info-row">
                      <span>Max</span>
                      <b>{hardMax}{q.max < (q.item.count || 1) && q.targetFreeKg !== undefined ? ` (place: ${q.targetFreeKg.toFixed(1)} kg)` : ''}</b>
                    </div>
                    {itemWeight > 0 && (
                      <div className="ni-quantity-info-row">
                        <span>Poids</span>
                        <b>{qtyKg.toFixed(1)} kg <span style={{ opacity: 0.5 }}>({itemWeight.toFixed(1)} kg / u.)</span></b>
                      </div>
                    )}
                  </div>
                  </div>
                  <div className="ni-rename-actions">
                    <button className="ni-rename-cancel" onClick={close}>Annuler</button>
                    <button className="ni-rename-confirm" onClick={submitQuantityTransfer} disabled={qty <= 0 || qty > hardMax}>
                      <Icon name="check" size={14} /> Confirmer
                    </button>
                  </div>
                </>
              )}
            </div>
          </div>
        );
      })()}

      {/* Notification */}
      {notification && (
        <div className="ni-notification">{notification.text}</div>
      )}

      {/* Loading Overlay */}
      {isLoading && (
        <div className="ni-loading-overlay">
          <div className="ni-loading-spinner"></div>
        </div>
      )}
    </div>
  );
};

export default Inventory;
