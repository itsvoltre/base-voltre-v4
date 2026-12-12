import React, { useState, useEffect, useCallback } from 'react';
import { generateAccentVars } from '@/utils/accentColors';
import { Icon, useScreenScale } from '@/kit';
import TabletShell from '@/kit/TabletShell';
import { FreejobTabletProps, FreejobMetier } from './types';
import './Freejob.css';
import './FreejobV3.gen.css';
import './FreejobV3.css';

const GetParentResourceName = () => 'voltre-core';

const ICON_MAP: Record<string, React.ReactNode> = {
  axe: <Icon name="carpenter" size={22} />,
  pool: <Icon name="waves" size={22} />,
  forklift: <Icon name="forklift" size={22} />,
};

const DEFAULT_IMAGES: Record<string, string> = {
  bucheron: 'nui://voltre-cache/images/freejobs/woodcuting.webp',
  cleanpool: 'nui://voltre-cache/images/freejobs/poolcleaner.webp',
  entrepot: 'nui://voltre-cache/images/freejobs/cariste.webp',
};

const FreejobTablet: React.FC<FreejobTabletProps> = ({ visible, onClose, primaryColor }) => {
  const [metiers, setMetiers] = useState<FreejobMetier[]>([]);
  const [hiding, setHiding] = useState(false);
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const accentColor = primaryColor || '#3b82f6';
  const screenScale = useScreenScale();

  useEffect(() => {
    const handler = (event: MessageEvent) => {
      const { action, data } = event.data || {};
      if (action === 'freejobTablet:setData' && data) {
        setMetiers(data.metiers || []);
      }
    };
    window.addEventListener('message', handler);
    return () => window.removeEventListener('message', handler);
  }, []);

  useEffect(() => {
    if (visible) {
      setSelectedId(null);
    }
  }, [visible]);

  const handleClose = useCallback(() => {
    setHiding(true);
    setTimeout(() => {
      setHiding(false);
      onClose();
      fetch(`https://${GetParentResourceName()}/freejobTablet:close`, { method: 'POST' }).catch(() => {});
    }, 250);
  }, [onClose]);

  const handleSelect = useCallback((metier: FreejobMetier) => {
    setSelectedId(metier.id);
    setTimeout(() => {
      fetch(`https://${GetParentResourceName()}/freejobTablet:selectJob`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ jobId: metier.id }),
      }).catch(() => {});
      setHiding(true);
      setTimeout(() => {
        setHiding(false);
        onClose();
      }, 250);
    }, 300);
  }, [onClose]);

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape' && visible) handleClose();
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [visible, handleClose]);

  if (!visible && !hiding) return null;

  // Un seul écran : pas de sections dans la barre (apps vide)
  return (
    <TabletShell
      className="fj-v3"
      apps={[]}
      active=""
      onSelect={() => {}}
      eyebrow={<>Emplois disponibles</>}
      title="Agence intérimaire"
      hiding={hiding}
      accent={accentColor}
    >
      <div
        className="fj-v3-legacy"
        style={{ zoom: screenScale, ...generateAccentVars('--fj-accent', accentColor) } as React.CSSProperties}
      >
        {/* Liste des emplois */}
        <div className="fj-tablet-list">
          {metiers.length === 0 ? (
            <div className="fj-tablet-loading">
              <Icon name="progress_activity" size={20} className="fj-spin" />
              <span>Chargement...</span>
            </div>
          ) : (
            metiers.map(m => (
              <div
                key={m.id}
                className={`fj-tablet-card ${selectedId === m.id ? 'fj-selected' : ''}`}
                onClick={() => handleSelect(m)}
              >
                <div className="fj-tablet-card-image">
                  <img src={m.image || DEFAULT_IMAGES[m.id] || DEFAULT_IMAGES.entrepot} alt={m.nom} />
                </div>
                <div className="fj-tablet-card-info">
                  <h3>{m.nom}</h3>
                  <p>{m.description}</p>
                  <div className="fj-tablet-card-meta">
                    <span className="fj-tablet-card-tag">
                      Rentabilité : {m.rentabilite}%
                    </span>
                  </div>
                </div>
                <div className="fj-tablet-card-arrow">
                  <Icon name="chevron_right" size={18} />
                </div>
              </div>
            ))
          )}
        </div>

        {/* Pied de page */}
        <div className="fj-tablet-footer">
          <span>La rémunération dépend de votre productivité et du bonus accumulé</span>
        </div>
      </div>
    </TabletShell>
  );
};

export default FreejobTablet;
