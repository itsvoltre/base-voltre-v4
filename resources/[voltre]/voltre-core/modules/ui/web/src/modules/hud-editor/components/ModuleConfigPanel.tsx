import React from 'react';
import { Icon } from '@/kit';
import { HUDModule, AnchorPoint, HUD_MODULES } from '../HUDModulesConfig';
import { getAnchorName } from '../../../utils/anchorPositioning';

const STATUS_BAR_META: Record<string, {
  key: 'mic' | 'health' | 'armor' | 'hunger' | 'thirst' | 'stamina' | 'oxygen';
  label: string;
  icon: string;
  value: number;
}> = {
  status_bar_mic:     { key: 'mic',     label: 'Microphone', icon: 'mic', value: 66 },
  status_bar_health:  { key: 'health',  label: 'Vie',        icon: 'favorite',            value: 75 },
  status_bar_armor:   { key: 'armor',   label: 'Armure',     icon: 'shield',           value: 60 },
  status_bar_hunger:  { key: 'hunger',  label: 'Faim',       icon: 'lunch_dining',           value: 80 },
  status_bar_thirst:  { key: 'thirst',  label: 'Soif',       icon: 'water_drop',          value: 55 },
  status_bar_stamina: { key: 'stamina', label: 'Stamina',    icon: 'sprint',   value: 90 },
  status_bar_oxygen:  { key: 'oxygen',  label: 'Oxygène',    icon: 'pulmonology',            value: 45 },
};

interface ModuleConfigPanelProps {
  module: HUDModule;
  anchor: AnchorPoint;
  enabled: boolean;
  colors: any;
  primaryColor: string;
  onChange: (partial: { anchor?: AnchorPoint; enabled?: boolean; colors?: any }) => void;
  onConfigureModule: (moduleId: string) => void;
}

const ModuleConfigPanel: React.FC<ModuleConfigPanelProps> = ({
  module,
  anchor,
  enabled,
  colors,
  primaryColor,
  onChange,
  onConfigureModule,
}) => {
  const isStatusBarSub = module.parentId === 'status_bars';
  const subMeta = isStatusBarSub ? STATUS_BAR_META[module.id] : null;
  const isStatusBarsParent = module.id === 'status_bars';

  const setColors = (next: any) => onChange({ colors: next });
  const patchColors = (patch: any) => onChange({ colors: { ...colors, ...patch } });

  const anchorOptions: AnchorPoint[] = [
    'top-left', 'top-center', 'top-right',
    'center-left', 'center', 'center-right',
    'bottom-left', 'bottom-center', 'bottom-right'
  ];

  const subBars = isStatusBarsParent
    ? HUD_MODULES.filter(m => m.parentId === 'status_bars')
    : [];

  return (
    <div className="space-y-6">
      {/* Activer / Désactiver */}
      {!module.alwaysEnabled ? (
        <section className="rounded-xl p-3.5" style={{ backgroundColor: 'var(--bg-secondary)' }}>
          <div className="flex items-center justify-between gap-3">
            <div className="min-w-0">
              <h3 className="text-sm font-semibold" style={{ color: 'var(--text-primary)' }}>
                Activer le module
              </h3>
              <p className="text-xs mt-0.5" style={{ color: 'var(--text-secondary)' }}>
                Affiche ou masque ce module dans le HUD
              </p>
            </div>
            <label className="relative inline-flex items-center cursor-pointer shrink-0">
              <input
                type="checkbox"
                checked={enabled}
                onChange={(e) => onChange({ enabled: e.target.checked })}
                className="sr-only peer"
              />
              <div
                className="w-11 h-6 rounded-full transition-all"
                style={{ backgroundColor: enabled ? primaryColor : 'var(--bg-tertiary)' }}
              >
                <div
                  className="absolute top-0.5 left-0.5 bg-white rounded-full h-5 w-5 transition-transform"
                  style={{ transform: enabled ? 'translateX(20px)' : 'translateX(0)' }}
                />
              </div>
            </label>
          </div>
        </section>
      ) : (
        <section className="rounded-xl p-3.5" style={{ backgroundColor: 'var(--bg-secondary)' }}>
          <h3 className="text-sm font-semibold" style={{ color: 'var(--text-primary)' }}>
            Module toujours actif
          </h3>
          <p className="text-xs mt-0.5" style={{ color: 'var(--text-secondary)' }}>
            Ce module est essentiel et ne peut pas être désactivé
          </p>
        </section>
      )}

      {/* Point d'ancrage */}
      {module.isDraggable && (
        <section>
          <h3 className="text-sm font-semibold mb-1" style={{ color: 'var(--text-primary)' }}>
            Point d'ancrage
          </h3>
          <p className="text-xs mb-3" style={{ color: 'var(--text-secondary)' }}>
            Définit le coin de référence pour positionner le module
          </p>
          <div className="grid grid-cols-3 gap-2">
            {anchorOptions.map((option) => {
              const active = anchor === option;
              return (
                <button
                  key={option}
                  onClick={() => onChange({ anchor: option })}
                  className="px-3 py-2 rounded-lg text-xs font-medium transition-all"
                  style={{
                    backgroundColor: active ? primaryColor : 'var(--bg-secondary)',
                    color: active ? 'var(--vt-on-accent)' : 'var(--text-secondary)',
                  }}
                >
                  {getAnchorName(option)}
                </button>
              );
            })}
          </div>
        </section>
      )}

      {/* Sous-barres (pour status_bars parent) */}
      {isStatusBarsParent && subBars.length > 0 && (
        <section>
          <h3 className="text-sm font-semibold mb-1" style={{ color: 'var(--text-primary)' }}>
            Barres individuelles
          </h3>
          <p className="text-xs mb-3" style={{ color: 'var(--text-secondary)' }}>
            Configure chaque barre individuellement (couleur, position)
          </p>
          <div className="grid grid-cols-2 gap-2">
            {subBars.map((bar) => {
              const meta = STATUS_BAR_META[bar.id];
              if (!meta) return null;
              const barColor = colors?.[meta.key] || primaryColor;
              return (
                <button
                  key={bar.id}
                  onClick={() => onConfigureModule(bar.id)}
                  className="flex items-center gap-3 px-3 py-2 rounded-lg transition-all hover:opacity-90"
                  style={{ backgroundColor: 'var(--bg-secondary)' }}
                >
                  <Icon name={meta.icon} size={16} style={{ color: barColor }} />
                  <span className="text-xs flex-1 text-left" style={{ color: 'var(--text-primary)' }}>
                    {meta.label}
                  </span>
                  <Icon name="settings" size={12} style={{ color: 'var(--text-tertiary)' }} />
                </button>
              );
            })}
          </div>
        </section>
      )}

      {/* Couleurs de toutes les barres (status_bars parent) */}
      {isStatusBarsParent && (
        <section>
          <div className="flex items-center justify-between mb-3">
            <div>
              <h3 className="text-sm font-semibold" style={{ color: 'var(--text-primary)' }}>
                Couleurs des barres
              </h3>
              <p className="text-xs mt-1" style={{ color: 'var(--text-secondary)' }}>
                Personnalise la couleur de chaque barre
              </p>
            </div>
            <button
              onClick={() => patchColors({ mic: undefined, health: undefined, armor: undefined, hunger: undefined, thirst: undefined, stamina: undefined, oxygen: undefined })}
              className="p-2 rounded-lg transition-colors"
              style={{ backgroundColor: 'var(--bg-secondary)', color: 'var(--text-primary)' }}
              title="Réinitialiser les couleurs"
            >
              <Icon name="undo" size={14} />
            </button>
          </div>
          <div className="grid grid-cols-2 gap-2">
            {[
              { key: 'mic', label: 'Microphone' },
              { key: 'health', label: 'Vie' },
              { key: 'armor', label: 'Armure' },
              { key: 'hunger', label: 'Faim' },
              { key: 'thirst', label: 'Soif' },
              { key: 'stamina', label: 'Stamina' },
              { key: 'oxygen', label: 'Oxygène' },
            ].map(({ key, label }) => (
              <div key={key} className="flex items-center justify-between rounded-lg p-2.5" style={{ backgroundColor: 'var(--bg-secondary)' }}>
                <label className="text-xs" style={{ color: 'var(--text-secondary)' }}>{label}</label>
                <input
                  type="color"
                  value={colors?.[key] || primaryColor}
                  onChange={(e) => patchColors({ [key]: e.target.value })}
                  className="w-8 h-8 rounded cursor-pointer bg-transparent"
                  style={{ border: 0 }}
                />
              </div>
            ))}
          </div>
        </section>
      )}

      {/* Couleur d'une barre individuelle */}
      {isStatusBarSub && subMeta && (
        <section>
          <div className="flex items-center justify-between mb-3">
            <div>
              <h3 className="text-sm font-semibold" style={{ color: 'var(--text-primary)' }}>
                Couleur « {subMeta.label} »
              </h3>
              <p className="text-xs mt-1" style={{ color: 'var(--text-secondary)' }}>
                Couleur de cette barre uniquement
              </p>
            </div>
            <button
              onClick={() => {
                const next = { ...colors };
                delete next[subMeta.key];
                setColors(next);
              }}
              className="p-2 rounded-lg transition-colors"
              style={{ backgroundColor: 'var(--bg-secondary)', color: 'var(--text-primary)' }}
              title="Réinitialiser"
            >
              <Icon name="undo" size={14} />
            </button>
          </div>
          <div className="flex items-center justify-between rounded-lg p-3" style={{ backgroundColor: 'var(--bg-secondary)' }}>
            <div className="flex items-center gap-3">
              <Icon name={subMeta.icon} size={18} style={{ color: colors?.[subMeta.key] || primaryColor }} />
              <span className="text-sm" style={{ color: 'var(--text-secondary)' }}>{subMeta.label}</span>
            </div>
            <input
              type="color"
              value={colors?.[subMeta.key] || primaryColor}
              onChange={(e) => patchColors({ [subMeta.key]: e.target.value })}
              className="w-10 h-10 rounded cursor-pointer bg-transparent"
              style={{ border: 0 }}
            />
          </div>
        </section>
      )}

      {/* Minimap */}
      {module.id === 'minimap' && (
        <section className="space-y-4">
          <div>
            <h3 className="text-sm font-semibold mb-1" style={{ color: 'var(--text-primary)' }}>Type de carte</h3>
            <p className="text-xs mb-3" style={{ color: 'var(--text-secondary)' }}>Forme de la minimap</p>
            <div className="flex gap-2">
              {[
                { key: 'square', label: '■ Carrée' },
                { key: 'circle', label: '● Ronde' },
              ].map(({ key, label }) => {
                const selected = (colors?.mapType || 'square') === key;
                return (
                  <button
                    key={key}
                    onClick={() => patchColors({ mapType: key })}
                    className="flex-1 px-4 py-2 rounded-lg transition-colors"
                    style={{
                      backgroundColor: selected ? primaryColor : 'var(--bg-secondary)',
                      color: selected ? 'var(--vt-on-accent)' : 'var(--text-secondary)',
                    }}
                  >
                    {label}
                  </button>
                );
              })}
            </div>
          </div>
          <div className="rounded-lg p-3 flex items-center justify-between" style={{ backgroundColor: 'var(--bg-secondary)' }}>
            <div>
              <h3 className="text-sm font-semibold" style={{ color: 'var(--text-primary)' }}>Uniquement en véhicule</h3>
              <p className="text-xs mt-1" style={{ color: 'var(--text-secondary)' }}>Cache la carte hors véhicule</p>
            </div>
            <label className="relative inline-flex items-center cursor-pointer">
              <input
                type="checkbox"
                checked={!!colors?.vehicleOnly}
                onChange={(e) => patchColors({ vehicleOnly: e.target.checked })}
                className="sr-only peer"
              />
              <div
                className="w-11 h-6 rounded-full transition-all"
                style={{ backgroundColor: colors?.vehicleOnly ? primaryColor : 'var(--bg-tertiary)' }}
              >
                <div
                  className="absolute top-0.5 left-0.5 bg-white rounded-full h-5 w-5 transition-transform"
                  style={{ transform: colors?.vehicleOnly ? 'translateX(20px)' : 'translateX(0)' }}
                />
              </div>
            </label>
          </div>
        </section>
      )}

      {/* Speedometer colors */}
      {module.id === 'speedometer' && (
        <section>
          <div className="flex items-center justify-between mb-3">
            <div>
              <h3 className="text-sm font-semibold" style={{ color: 'var(--text-primary)' }}>Couleurs du compteur</h3>
              <p className="text-xs mt-1" style={{ color: 'var(--text-secondary)' }}>Vitesse et carburant</p>
            </div>
            <button
              onClick={() => setColors({ ...(colors || {}), speed: undefined, fuel: undefined })}
              className="p-2 rounded-lg transition-colors"
              style={{ backgroundColor: 'var(--bg-secondary)', color: 'var(--text-primary)' }}
              title="Réinitialiser"
            >
              <Icon name="undo" size={14} />
            </button>
          </div>
          <div className="grid grid-cols-2 gap-3">
            {[
              { key: 'speed', label: 'Vitesse' },
              { key: 'fuel', label: 'Carburant' },
            ].map(({ key, label }) => (
              <div key={key} className="flex items-center justify-between rounded-lg p-3" style={{ backgroundColor: 'var(--bg-secondary)' }}>
                <label className="text-sm" style={{ color: 'var(--text-secondary)' }}>{label}</label>
                <input
                  type="color"
                  value={colors?.[key] || primaryColor}
                  onChange={(e) => patchColors({ [key]: e.target.value })}
                  className="w-9 h-9 rounded cursor-pointer bg-transparent"
                  style={{ border: 0 }}
                />
              </div>
            ))}
          </div>
        </section>
      )}

      {/* Variant selector (speedometer / ammo) */}
      {(module.id === 'speedometer' || module.id === 'ammo') && (
        <section>
          <h3 className="text-sm font-semibold mb-1" style={{ color: 'var(--text-primary)' }}>Type d'affichage</h3>
          <p className="text-xs mb-3" style={{ color: 'var(--text-secondary)' }}>
            {module.id === 'speedometer'
              ? 'Compteur holographique 3D ou affichage 2D classique'
              : 'Hologramme 3D de munitions ou 2D à côté de la minimap'}
          </p>
          <div className="grid grid-cols-2 gap-2">
            {[
              { key: 'hologram', label: 'Hologramme 3D', sub: 'Par défaut' },
              { key: '2d', label: 'Affichage 2D', sub: 'Classique' },
            ].map(({ key, label, sub }) => {
              const selected = (colors?.variant || 'hologram') === key;
              return (
                <button
                  key={key}
                  onClick={() => patchColors({ variant: key })}
                  className="px-3 py-2.5 rounded-lg transition-colors flex flex-col items-start"
                  style={{
                    backgroundColor: selected ? primaryColor : 'var(--bg-secondary)',
                    color: selected ? 'var(--vt-on-accent)' : 'var(--text-secondary)',
                  }}
                >
                  <span className="text-sm font-medium">{label}</span>
                  <span className="text-[10px] opacity-70 mt-0.5">{sub}</span>
                </button>
              );
            })}
          </div>
        </section>
      )}

      {/* 3D UI */}
      {module.id === 'ui_3d' && (
        <section className="space-y-5">
          <div>
            <h3 className="text-sm font-semibold mb-1" style={{ color: 'var(--text-primary)' }}>Pack graphique</h3>
            <p className="text-xs mb-3" style={{ color: 'var(--text-secondary)' }}>
              Pack Réaliste = fond sombre derrière le texte des hologrammes (utile si reflets gênants)
            </p>
            <div className="flex gap-2">
              {[
                { key: 'basic', label: 'Vanilla' },
                { key: 'realistic', label: 'Pack Réaliste' },
              ].map(({ key, label }) => {
                const selected = (colors?.packMode || 'basic') === key;
                return (
                  <button
                    key={key}
                    onClick={() => patchColors({ packMode: key })}
                    className="flex-1 px-4 py-2 rounded-lg transition-colors"
                    style={{
                      backgroundColor: selected ? primaryColor : 'var(--bg-secondary)',
                      color: selected ? 'var(--vt-on-accent)' : 'var(--text-secondary)',
                    }}
                  >
                    {label}
                  </button>
                );
              })}
            </div>
          </div>
          <div>
            <h3 className="text-sm font-semibold mb-1" style={{ color: 'var(--text-primary)' }}>Qualité de rendu</h3>
            <p className="text-xs mb-3" style={{ color: 'var(--text-secondary)' }}>
              Résolution des textures 3D. Baisser si pertes de FPS.
            </p>
            <div className="grid grid-cols-3 gap-2">
              {[
                { key: 'low', label: 'Basse', sub: '512×512' },
                { key: 'medium', label: 'Moyenne', sub: '1024×1024' },
                { key: 'high', label: 'Haute', sub: '2048×2048' },
              ].map(({ key, label, sub }) => {
                const selected = (colors?.quality || 'medium') === key;
                return (
                  <button
                    key={key}
                    onClick={() => patchColors({ quality: key })}
                    className="px-3 py-2.5 rounded-lg transition-colors flex flex-col items-start"
                    style={{
                      backgroundColor: selected ? primaryColor : 'var(--bg-secondary)',
                      color: selected ? 'var(--vt-on-accent)' : 'var(--text-secondary)',
                    }}
                  >
                    <span className="text-sm font-medium">{label}</span>
                    <span className="text-[10px] opacity-70 mt-0.5">{sub}</span>
                  </button>
                );
              })}
            </div>
          </div>
        </section>
      )}

      {/* Aperçu ancrage */}
      {module.isDraggable && (
        <section>
          <h3 className="text-sm font-semibold mb-2" style={{ color: 'var(--text-primary)' }}>Aperçu de l'ancrage</h3>
          <div className="relative w-full h-32 rounded-lg" style={{ backgroundColor: 'var(--bg-secondary)' }}>
            <div
              className="absolute w-3 h-3 rounded-full"
              style={{
                backgroundColor: primaryColor,
                left: anchor.includes('left') ? '0' : anchor.includes('right') ? '100%' : '50%',
                top: anchor.includes('top') ? '0' : anchor.includes('bottom') ? '100%' : '50%',
                transform: 'translate(-50%, -50%)',
              }}
            />
            <div className="absolute inset-0 flex items-center justify-center">
              <div
                className="w-16 h-12 rounded"
                style={{ backgroundColor: 'var(--vt-surface-sel)' }}
              />
            </div>
          </div>
        </section>
      )}
    </div>
  );
};

export default ModuleConfigPanel;
