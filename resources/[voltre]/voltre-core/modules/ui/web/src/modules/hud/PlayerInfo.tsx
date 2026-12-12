import React, { useState, useEffect } from 'react';
import { hudPositionManager } from '../../utils/hudPositionManager';
import { getAnchorTransform } from '../../utils/anchorPositioning';
import { HUD_MODULES } from '../hud-editor/HUDModulesConfig';
import { Icon } from '@/kit';
import './PlayerInfo.css';

/*
 * Infos joueur : bandeau de pastilles (piste B, choisie par Voltre le 11/12/2026,
 * seule présentation disponible). Une ligne en haut de l'écran : métier, groupe,
 * argent (liquide, banque, sale), puis l'ID et le logo du serveur au bord.
 * Le groupe et l'argent sale n'apparaissent que si le joueur en a.
 */

interface PlayerInfoProps {
  serverConfig: {
    serverName: string;
    serverColor: string;
    serverIcon: string;
    serverDiscord: string;
  };
  primaryColor?: string;
  hudEditorOpen?: boolean;
  previewMode?: boolean;
  previewPosition?: { x: number; y: number };
  previewAnchor?: string;
  globalConfig?: {
    primaryColor: string;
    theme: 'dark' | 'light';
    style: 'modern' | 'compact';
  };
}

interface PlayerData {
  firstName: string;
  lastName: string;
  tempId: string;
  money: number;
  bank: number;
  dirtyMoney: number;
  job: string;
  jobGrade: string;
  illegalGroup: string;
  illegalGrade: string;
}

const PREVIEW_DATA: PlayerData = {
  firstName: 'Tony',
  lastName: 'Vega',
  tempId: '12',
  money: 13757,
  bank: 52480,
  dirtyMoney: 80315,
  job: 'Mécano',
  jobGrade: "Chef d'atelier",
  illegalGroup: 'The Families',
  illegalGrade: 'Soldat',
};

const EMPTY_DATA: PlayerData = {
  firstName: '',
  lastName: '',
  tempId: '',
  money: 0,
  bank: 0,
  dirtyMoney: 0,
  job: 'Citoyen',
  jobGrade: '',
  illegalGroup: '',
  illegalGrade: '',
};

const formatMoney = (amount: number): string => `${Math.round(amount || 0).toLocaleString('fr-FR')} $`;

const PlayerInfo: React.FC<PlayerInfoProps> = ({
  serverConfig,
  hudEditorOpen = false,
  previewMode = false,
  previewAnchor,
}) => {
  const [visible, setVisible] = useState(true);
  const [show, setShow] = useState(true);
  const [actualPosition, setActualPosition] = useState<{ x: number; y: number; anchor: string } | null>(null);
  const [data, setData] = useState<PlayerData>(previewMode ? PREVIEW_DATA : EMPTY_DATA);

  // Apparition et disparition avec le délai de l'animation
  useEffect(() => {
    if (previewMode) { setShow(true); setVisible(true); return; }
    if (visible) { setShow(true); return; }
    const t = setTimeout(() => setShow(false), 300);
    return () => clearTimeout(t);
  }, [visible, previewMode]);

  // Position enregistrée dans l'éditeur du HUD
  useEffect(() => {
    if (previewMode) return;
    const readPositionFromStorage = () => {
      try {
        const saved = localStorage.getItem('hudLayout');
        if (!saved) return;
        const mod = JSON.parse(saved).find((m: any) => m.id === 'player_info');
        if (mod) setActualPosition({ x: mod.position.x, y: mod.position.y, anchor: mod.anchor || 'top-right' });
      } catch (e) { /* mise en page illisible : position par défaut */ }
    };
    hudPositionManager.onReady(() => {
      const savedPos = hudPositionManager.getPosition('player_info');
      if (savedPos) setActualPosition(savedPos);
    });
    window.addEventListener('hudLayoutChanged', readPositionFromStorage);
    return () => window.removeEventListener('hudLayoutChanged', readPositionFromStorage);
  }, [previewMode]);

  // Messages NUI (mêmes champs qu'avant, plus `bank`)
  useEffect(() => {
    if (previewMode) return;
    const handleMessage = (event: MessageEvent) => {
      const d = event.data;
      switch (d.action || d.type) {
        case 'playerInfo':
          setData({
            firstName: d.firstName || '',
            lastName: d.lastName || '',
            tempId: d.tempId || '',
            money: d.money || 0,
            bank: d.bank || 0,
            dirtyMoney: d.dirtyMoney || 0,
            job: d.job || 'Citoyen',
            jobGrade: d.jobGrade || '',
            illegalGroup: d.illegalGroup || '',
            illegalGrade: d.illegalGrade || '',
          });
          setVisible(true);
          break;
        case 'show':
          setVisible(true);
          break;
        case 'pause':
          setVisible(false);
          break;
      }
    };
    window.addEventListener('message', handleMessage);
    return () => window.removeEventListener('message', handleMessage);
  }, [previewMode]);

  if (!show && !previewMode) return null;
  if (hudEditorOpen && !previewMode) return null;

  const defaultConfig = HUD_MODULES.find(m => m.id === 'player_info');
  const positionStyle: React.CSSProperties = previewMode
    ? { position: 'relative', left: 0, top: 0, transform: 'none' }
    : actualPosition
      ? { position: 'fixed', left: `${actualPosition.x}%`, top: `${actualPosition.y}%`, transform: getAnchorTransform(actualPosition.anchor as any) }
      : defaultConfig
        ? { position: 'fixed', left: `${defaultConfig.defaultPosition.x}%`, top: `${defaultConfig.defaultPosition.y}%`, transform: getAnchorTransform(defaultConfig.anchor as any) }
        : { position: 'fixed', right: '20px', top: '20px' };

  const anchor = previewAnchor || actualPosition?.anchor || defaultConfig?.anchor || 'top-right';
  const leftAnchored = anchor.includes('left');
  const hasGroup = !!data.illegalGroup && data.illegalGroup !== 'unemployed2';
  const job = data.jobGrade ? `${data.job} · ${data.jobGrade}` : data.job;

  return (
    <div className="pinfo-outer" style={{ ...positionStyle, width: 'max-content', zIndex: 100 }}>
      <div className={`pib ${visible || previewMode ? 'pib-in' : 'pib-out'} ${leftAnchored ? 'pib-left' : ''}`}>
        <div className="pib-chip">
          <Icon name="work" className="pib-icon" />
          <span className="pib-text">{job}</span>
        </div>

        {hasGroup && (
          <div className="pib-chip">
            <Icon name="flag" className="pib-icon" />
            <span className="pib-text">{data.illegalGroup}</span>
          </div>
        )}

        <div className="pib-chip pib-money">
          <span className="pib-amount">
            <Icon name="payments" className="pib-icon" />
            <span className="pib-value">{formatMoney(data.money)}</span>
          </span>
          <span className="pib-amount">
            <Icon name="account_balance" className="pib-icon" />
            <span className="pib-value">{formatMoney(data.bank)}</span>
          </span>
          {data.dirtyMoney > 0 && (
            <span className="pib-amount">
              <span className="pib-label">Sale</span>
              <span className="pib-value">{formatMoney(data.dirtyMoney)}</span>
            </span>
          )}
        </div>

        <div className="pib-chip pib-id">
          <span className="pib-text pib-strong">ID {data.tempId || '—'}</span>
          {serverConfig?.serverIcon && (
            <img
              className="pib-logo"
              src={serverConfig.serverIcon}
              alt=""
              onError={(e) => { (e.target as HTMLImageElement).style.display = 'none'; }}
            />
          )}
        </div>
      </div>
    </div>
  );
};

export default PlayerInfo;
