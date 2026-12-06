import React, { useRef, useLayoutEffect, useState } from 'react';
import { Hand, Gift, Pen, Trash2, Backpack, ShieldOff, Weight } from 'lucide-react';
import { InventoryItem, isBagItem } from '../types';
import { TYPE_LABELS, getItemImageSrc, handleImgError, isLicenseItem, LICENSE_TYPE_LABELS, LICENSE_CATEGORY_LABELS, isKevlarItem, KEVLAR_TYPE_LABELS, KEVLAR_TYPE_COLORS, getKevlarDurability, getKevlarProtection } from './utils';
import { soundManager } from '@core/SoundManager';

interface ContextMenuProps {
  item: InventoryItem;
  x: number;
  y: number;
  playerSex: 'male' | 'female';
  failedImages: React.MutableRefObject<Set<string>>;
  onUse: (item: InventoryItem) => void;
  onGive: (item: InventoryItem) => void;
  onDrop: (item: InventoryItem) => void;
  onRename: (item: InventoryItem) => void;
  onOpenBag?: (item: InventoryItem) => void;
  kevlarExtraId?: string | number | null;
  onKevlarUnequip?: () => void;
}

const ContextMenu: React.FC<ContextMenuProps> = ({
  item, x, y, playerSex, failedImages,
  onUse, onGive, onDrop, onRename, onOpenBag, kevlarExtraId, onKevlarUnequip,
}) => {
  const ref = useRef<HTMLDivElement>(null);
  const [pos, setPos] = useState({ left: x, top: y });

  useLayoutEffect(() => {
    if (!ref.current) { setPos({ left: x, top: y }); return; }
    const el = ref.current;
    const rect = el.getBoundingClientRect();
    const vw = window.innerWidth;
    const vh = window.innerHeight;
    const margin = 8;

    let left = x;
    let top = y;

    // Clamp right edge
    if (left + rect.width > vw - margin) {
      left = vw - rect.width - margin;
    }
    // Clamp left edge
    if (left < margin) left = margin;
    // Clamp bottom edge
    if (top + rect.height > vh - margin) {
      top = vh - rect.height - margin;
    }
    // Clamp top edge
    if (top < margin) top = margin;

    setPos({ left, top });
  }, [x, y]);

  const desc = item.description || item.metadata?.description;
  const isOwnKevlar = isKevlarItem(item) && kevlarExtraId != null && item.extra?.identifier != null
    && String(kevlarExtraId) === String(item.extra.identifier) && !!onKevlarUnequip;
  const hover = () => soundManager.play('hover');
  const run = (fn: () => void) => () => { soundManager.play('click'); fn(); };

  return (
  <div
    ref={ref}
    className="ni-context-menu"
    style={{ left: pos.left, top: pos.top }}
    onClick={(e) => e.stopPropagation()}
  >
    {/* En-tête : vignette claire façon grille du creator, puis intitulé */}
    <div className="ni-ctx-header">
      <div className="ni-ctx-thumb">
        <img
          src={getItemImageSrc(item, playerSex, failedImages.current)}
          alt=""
          onError={(e) => handleImgError(e, item, failedImages.current)}
          draggable={false}
        />
      </div>
      <div className="ni-ctx-header-text">
        <div className="ni-ctx-eyebrow">
          {TYPE_LABELS[item.type] || item.type}
          {item.count > 1 ? ` · ×${item.count}` : ''}
        </div>
        <div className="ni-ctx-header-name">
          {item.metadata?.title || item.label || item.name}
        </div>
        {item.weight != null && item.weight > 0 && (
          <div className="ni-ctx-weight">
            <Weight size={10} /> {(item.weight * (item.count || 1)).toFixed(1)} kg
          </div>
        )}
      </div>
    </div>

    {desc && <p className="ni-ctx-desc">{desc}</p>}

    {isKevlarItem(item) && item.metadata && (() => {
      const kDur = getKevlarDurability(item);
      const kColor = KEVLAR_TYPE_COLORS[item.name] || '#3b82f6';
      return (
        <div className="ni-ctx-card">
          <div className="ni-ctx-card-title" style={{ color: kColor }}>
            {KEVLAR_TYPE_LABELS[item.name] || item.label}
          </div>
          <div className="ni-ctx-row">
            <span className="ni-ctx-row-label">Protection</span>
            <span className="ni-ctx-row-value">{getKevlarProtection(item)}%</span>
          </div>
          <div className="ni-ctx-row">
            <span className="ni-ctx-row-label">Durabilité</span>
            <span className="ni-ctx-row-value">{kDur.current} / {kDur.max}</span>
          </div>
          <div className="ni-ctx-bar">
            <div className="ni-ctx-bar-fill" style={{ width: `${kDur.pct}%`, backgroundColor: kColor }} />
          </div>
        </div>
      );
    })()}

    {isLicenseItem(item) && item.metadata && (
      <div className={`ni-ctx-card ni-ctx-license-${item.name}`}>
        <div className="ni-ctx-card-title ni-ctx-license-type">
          {LICENSE_TYPE_LABELS[item.name] || item.label}
        </div>
        <div className="ni-ctx-row">
          <span className="ni-ctx-row-label">Nom</span>
          <span className="ni-ctx-row-value">{item.metadata.lastname} {item.metadata.firstname}</span>
        </div>
        {item.metadata.birthday && (
          <div className="ni-ctx-row">
            <span className="ni-ctx-row-label">Naissance</span>
            <span className="ni-ctx-row-value">{item.metadata.birthday}</span>
          </div>
        )}
        {item.metadata.sex && (
          <div className="ni-ctx-row">
            <span className="ni-ctx-row-label">Sexe</span>
            <span className="ni-ctx-row-value">{item.metadata.sex}</span>
          </div>
        )}
        {item.name !== 'identity_card' && item.metadata.licenses && Object.keys(item.metadata.licenses).length > 0 && (
          <div className="ni-ctx-license-cats">
            {Object.keys(item.metadata.licenses).filter(k => item.metadata!.licenses[k] && LICENSE_CATEGORY_LABELS[k]).map(k => (
              <span key={k} className="ni-ctx-license-cat">{LICENSE_CATEGORY_LABELS[k]}</span>
            ))}
          </div>
        )}
      </div>
    )}

    {(item.serialnumber || item.permanent) && (
      <div className="ni-ctx-card">
        {item.serialnumber && (
          <div className="ni-ctx-row">
            <span className="ni-ctx-row-label">N° de série</span>
            <span className="ni-ctx-row-value ni-ctx-mono">{item.serialnumber}</span>
          </div>
        )}
        {item.permanent && <span className="ni-ctx-badge">Arme permanente</span>}
      </div>
    )}

    {item.durability !== undefined && item.durability > 0 && (() => {
      const left = Math.max(0, 100 - item.durability);
      return (
        <div className="ni-ctx-card">
          <div className="ni-ctx-row">
            <span className="ni-ctx-row-label">Durabilité</span>
            <span className="ni-ctx-row-value">{left}%</span>
          </div>
          <div className="ni-ctx-bar">
            <div
              className="ni-ctx-bar-fill"
              style={{
                width: `${left}%`,
                backgroundColor: left > 60 ? 'var(--ni-accent, #646464)' : left > 30 ? '#f39c12' : '#e74c3c',
              }}
            />
          </div>
        </div>
      );
    })()}

    <div className="ni-ctx-section-title">Actions</div>
    <div className="ni-ctx-actions">
      {isBagItem(item) && onOpenBag && (
        <button className="ni-ctx-btn ni-ctx-wide" onClick={run(() => onOpenBag(item))} onMouseEnter={hover}>
          <Backpack size={14} /> Ouvrir le sac
        </button>
      )}
      {isOwnKevlar && (
        <button className="ni-ctx-btn ni-ctx-wide" onClick={run(() => onKevlarUnequip!())} onMouseEnter={hover}>
          <ShieldOff size={14} /> Retirer le gilet
        </button>
      )}
      <button className="ni-ctx-btn ni-ctx-primary ni-ctx-wide" onClick={run(() => onUse(item))} onMouseEnter={hover}>
         Utiliser
      </button>
      <button className="ni-ctx-btn" onClick={run(() => onRename(item))} onMouseEnter={hover}>
         Renommer
      </button>
      <button className="ni-ctx-btn" onClick={run(() => onGive(item))} onMouseEnter={hover}>
         Donner
      </button>
      <button className="ni-ctx-btn ni-ctx-danger" onClick={run(() => onDrop(item))} onMouseEnter={hover}>
         Jeter
      </button>
    </div>
  </div>
  );
};

export default React.memo(ContextMenu);
