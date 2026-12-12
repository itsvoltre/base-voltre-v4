import React, { useState, useEffect, useCallback, useMemo } from 'react';
import { useScreenScale } from '@/kit';
import TabletShell from '@/kit/TabletShell';
import { DeviceConfig, DeviceDifficulty, DeviceStatus, IllegalDeviceProps } from './types';
import CrewApp from './apps/CrewApp';
import MarketApp from './apps/MarketApp';
import './IllegalDevice.css';
import './IllegalDeviceV3.gen.css';
import './IllegalDeviceV3.css';

const GetParentResourceName = () => 'voltre-core';

// Apps de la tablette, en sections du cadre commun (libellé court, titre complet, icône Material).
// L'app « Contacts » (désactivée, sans contenu) n'apparaît plus.
const APPS: { id: 'gofast' | 'crew'; label: string; title: string; icon: string }[] = [
  { id: 'gofast', label: 'Go-Fast', title: 'Go-Fast', icon: 'local_shipping' },
  { id: 'crew', label: 'Groupe', title: 'Organisation', icon: 'group' },
];

type Screen = 'home' | 'gofast' | 'crew' | 'market';

const IllegalDevice: React.FC<IllegalDeviceProps> = ({ visible, onClose, primaryColor }) => {
  const [hiding, setHiding] = useState(false);
  const [screen, setScreen] = useState<Screen>('gofast');
  const [config, setConfig] = useState<DeviceConfig>({ difficulties: [] });
  const [status, setStatus] = useState<DeviceStatus>({});
  const screenScale = useScreenScale();

  // À l'ouverture : première app (l'écran verrouillé et la grille d'apps sont remplacés par la barre du cadre)
  useEffect(() => {
    if (!visible) return;
    setScreen('gofast');
    setHiding(false);
  }, [visible]);

  useEffect(() => {
    const onMsg = (e: MessageEvent) => {
      const { action, data } = e.data || {};
      if (action === 'illegalDevice:setConfig') setConfig(data || { difficulties: [] });
      if (action === 'illegalDevice:gofast:status') setStatus(data || {});
    };
    window.addEventListener('message', onMsg);
    return () => window.removeEventListener('message', onMsg);
  }, []);

  const close = useCallback(() => {
    setHiding(true);
    setTimeout(() => {
      onClose();
      fetch(`https://${GetParentResourceName()}/illegalDevice:close`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: '{}',
      }).catch(() => { });
      setHiding(false);
    }, 250);
  }, [onClose]);

  useEffect(() => {
    if (!visible) return;
    const k = (e: KeyboardEvent) => { if (e.key === 'Escape') close(); };
    window.addEventListener('keydown', k);
    return () => window.removeEventListener('keydown', k);
  }, [visible, close]);

  const startMission = async (id: string) => {
    if (status.active) return;
    if (status.cooldown && status.cooldown > 0) return;
    await fetch(`https://${GetParentResourceName()}/illegalDevice:gofast:request`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ difficulty: id }),
    }).catch(() => { });
  };

  if (!visible && !hiding) return null;

  // Le marché noir s'ouvre depuis l'organisation : la section reste « Groupe »
  const activeApp = screen === 'market' || screen === 'home' ? 'crew' : screen;
  const title = screen === 'market' ? 'Marché noir' : (APPS.find(a => a.id === activeApp)?.title || 'Go-Fast');

  return (
    <TabletShell
      className="idev-v3"
      apps={APPS.map(a => ({ id: a.id, label: a.label, icon: a.icon }))}
      active={activeApp}
      onSelect={(id) => setScreen(id as Screen)}
      eyebrow={<>Tablette illégale</>}
      title={title}
      hiding={hiding}
      accent={primaryColor || undefined}
    >
      <div className="idev-v3-legacy" style={{ zoom: screenScale } as React.CSSProperties}>
        {screen === 'gofast' && (
          <GoFastApp
            config={config}
            status={status}
            onBack={() => setScreen('gofast')}
            onStart={startMission}
          />
        )}

        {(screen === 'crew' || screen === 'home') && (
          <CrewApp onBack={() => setScreen('crew')} onOpenMarket={() => setScreen('market')} />
        )}

        {screen === 'market' && (
          <MarketApp onBack={() => setScreen('crew')} />
        )}
      </div>
    </TabletShell>
  );
};

// ============================================================================
// GoFast App
// ============================================================================

interface GoFastAppProps {
  config: DeviceConfig;
  status: DeviceStatus;
  onBack: () => void;
  onStart: (id: string) => void;
}

const GF_IMAGES: Record<string, string> = {
  easy: 'gfdeb.webp',
  medium: 'gfmoy.webp',
  expert: 'gfexp.webp',
};

const GoFastApp: React.FC<GoFastAppProps> = ({ config, status, onStart }) => {
  const locked = !!status.active || (status.cooldown ?? 0) > 0;
  const cooldownLabel = useMemo(() => {
    if (!status.cooldown || status.cooldown <= 0) return null;
    const m = Math.ceil(status.cooldown / 60);
    return `${m} min`;
  }, [status.cooldown]);

  const formatDistance = (m: number) => {
    if (m >= 1000) return `${(m / 1000).toFixed(0)} km`;
    return `${m} m`;
  };

  return (
    <div className="idev-app-view">
      <div className="idev-app-bar">
        <div className="idev-app-title">
          <small>Choisis ta difficulté</small>
        </div>
      </div>

      {status.active && (
        <div className="idev-banner idev-banner-warn">
          Mission en cours. Termine ta livraison avant d'en démarrer une autre.
        </div>
      )}
      {!status.active && cooldownLabel && (
        <div className="idev-banner">Cooldown actif : {cooldownLabel}</div>
      )}

      <div className="idev-cards">
        {config.difficulties.map((d: DeviceDifficulty, idx: number) => {
          const variant = idx === 0 ? 'easy' : idx === 1 ? 'medium' : 'hard';
          const img = GF_IMAGES[d.id] ?? (idx === 0 ? 'gfdeb.webp' : idx === 1 ? 'gfmoy.webp' : 'gfexp.webp');
          return (
            <div
              key={d.id}
              className={`idev-gf-card idev-gf-${variant}`}
            >
              <div className="idev-gf-bg" style={{ backgroundImage: `url('nui://voltre-cache/images/illegaltablet/${img}')` }} />
              <div className="idev-gf-reward">
                ${d.payment[0].toLocaleString()} — ${d.payment[1].toLocaleString()}
              </div>
              <div className="idev-gf-body">
                <div className="idev-gf-dist">{formatDistance(d.distance)}</div>
                <div className="idev-gf-label">{d.label}</div>
                <p className="idev-gf-desc">{d.description}</p>
                <button
                  className="idev-gf-cta"
                  disabled={locked}
                  onClick={() => onStart(d.id)}
                >
                  {locked ? 'Indisponible' : 'Démarrer'}
                </button>
              </div>
            </div>
          );
        })}
        {config.difficulties.length === 0 && (
          <div className="idev-empty">Chargement des contrats…</div>
        )}
      </div>
    </div>
  );
};

export default IllegalDevice;
