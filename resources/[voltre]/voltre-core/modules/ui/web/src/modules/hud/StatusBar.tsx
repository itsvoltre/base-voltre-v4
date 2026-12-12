import React, { useState, useEffect } from 'react';
import { hudPositionManager } from '../../utils/hudPositionManager';
import { getAnchorTransform } from '../../utils/anchorPositioning';
import { HUD_MODULES } from '../hud-editor/HUDModulesConfig';
import { Icon } from '@/kit';
import './StatusRing.css';

/*
 * Jauge vitale du HUD : un anneau par besoin (piste C, choisie par Voltre le 11/12/2026,
 * seul style disponible). L'anneau se vide autour de l'icône ; sous 25 % il passe au
 * rouge d'alerte et respire. Le micro : l'anneau donne la portée de la voix, l'icône
 * passe à l'accent quand le joueur parle.
 */

export type StatusBarId = 'mic' | 'health' | 'armor' | 'hunger' | 'thirst' | 'stamina' | 'oxygen';

interface StatusBarProps {
  barId: StatusBarId;
  value: number;
  /** Nom de l'icône Material (ex. "favorite"). */
  icon: string;
  /** Couleur de l'anneau (accent par défaut, ou celle choisie dans l'éditeur). */
  color: string;
  /** Micro seulement : le joueur parle en ce moment. */
  talking?: boolean;
  previewMode?: boolean;
  previewPosition?: { x: number; y: number };
  hudEditorOpen?: boolean;
  visible?: boolean;
}

// Géométrie de l'anneau dans un repère de 54 × 54 (épaisseur 4, sans piste)
const R = 22;
const CIRC = 2 * Math.PI * R;

const StatusBar: React.FC<StatusBarProps> = ({
  barId,
  value,
  icon,
  color,
  talking = false,
  previewMode = false,
  previewPosition,
  visible = true,
}) => {
  const [actualPosition, setActualPosition] = useState<{ x: number; y: number; anchor: string } | null>(null);
  const [show, setShow] = useState(false);
  const [animState, setAnimState] = useState<'entering' | 'leaving' | 'idle'>('idle');

  useEffect(() => {
    if (previewMode) return;
    hudPositionManager.onReady(() => {
      const savedPos = hudPositionManager.getPosition(`status_bar_${barId}`);
      if (savedPos) setActualPosition(savedPos);
    });
  }, [previewMode, barId]);

  useEffect(() => {
    if (visible || previewMode) {
      setShow(true);
      setAnimState('entering');
      const t = setTimeout(() => setAnimState('idle'), 300);
      return () => clearTimeout(t);
    }
    setAnimState('leaving');
    const t = setTimeout(() => { setShow(false); setAnimState('idle'); }, 300);
    return () => clearTimeout(t);
  }, [visible, previewMode]);

  if (!show && !previewMode) return null;

  const defaultConfig = HUD_MODULES.find(m => m.id === `status_bar_${barId}`);
  const positionStyle: React.CSSProperties = previewMode && previewPosition
    ? { left: '0px', top: '0px', transform: 'none' }
    : actualPosition
    ? { left: `${actualPosition.x}%`, top: `${actualPosition.y}%`, transform: getAnchorTransform(actualPosition.anchor as any) }
    : defaultConfig
    ? { left: `${defaultConfig.defaultPosition.x}%`, top: `${defaultConfig.defaultPosition.y}%`, transform: getAnchorTransform(defaultConfig.anchor as any) }
    : {};

  const fill = Math.max(0, Math.min(100, value));
  const isMic = barId === 'mic';
  const isLow = !isMic && fill <= 25 && fill > 0;
  const ringColor = isLow ? 'var(--vt-danger)' : color;

  const ringClass = [
    'sr-ring',
    animState === 'entering' ? 'sr-entering' : '',
    animState === 'leaving' ? 'sr-leaving' : '',
    isLow && animState === 'idle' ? 'sr-low' : '',
    isMic ? (talking ? 'sr-talking' : 'sr-silent') : '',
  ].filter(Boolean).join(' ');

  return (
    <div
      className={`sr-wrapper ${previewMode ? '' : 'fixed'}`}
      style={{ ...positionStyle, ['--sr-color' as any]: ringColor, zIndex: 100 }}
    >
      <div className={ringClass}>
        <svg className="sr-svg" viewBox="0 0 54 54" aria-hidden="true">
          {/* Le rond s'arrête au bord extérieur de l'anneau : aucun contour autour */}
          <circle className="sr-disc" cx="27" cy="27" r={R + 2} />
          <circle
            className="sr-progress"
            cx="27"
            cy="27"
            r={R}
            strokeDasharray={`${((fill / 100) * CIRC).toFixed(2)} ${CIRC.toFixed(2)}`}
          />
        </svg>
        <Icon name={icon} className="sr-icon" />
      </div>
    </div>
  );
};

export default React.memo(StatusBar);
