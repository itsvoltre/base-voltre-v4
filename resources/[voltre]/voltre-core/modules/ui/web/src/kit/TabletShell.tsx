/**
 * Cadre commun des tablettes (maquette « Tablette 2 v3 », validée le 11/12/2026).
 *
 * Plein écran sur le jeu assombri : barre des sections à gauche (la section
 * choisie en accent), en-tête (surtitre + grand titre), contenu, rappel des
 * touches en bas. Chaque tablette garde ses pages et ses rappels Lua : elle
 * passe juste ses sections et son contenu au cadre.
 *
 * Touches : Échap ferme (géré par la tablette), Tab passe à la section
 * suivante, Maj+Tab à la précédente (sauf dans un champ de saisie).
 */
import React, { useEffect, useState } from 'react';
import { Icon, KeyCap } from './index';
import './tablet.css';

export interface TabletApp {
  id: string;
  label: string;
  /** Nom d'icône Material Symbols */
  icon: string;
  /** Pastille de compteur (annonces en attente, missions à réclamer…) ; masquée à 0 */
  count?: number;
}

interface TabletShellProps {
  apps: TabletApp[];
  active: string;
  onSelect: (id: string) => void;
  /** Logo affiché au-dessus des sections (logo de la société, du serveur…) */
  logo?: string;
  /** Icône Material affichée à la place du logo quand il n'y en a pas */
  logoIcon?: string;
  /** Petite ligne au-dessus du titre : contexte (société, grade…) */
  eyebrow?: React.ReactNode;
  title: React.ReactNode;
  /** Contenu à droite du titre (boutons, statut) */
  headerRight?: React.ReactNode;
  /** Vrai pendant l'animation de fermeture */
  hiding?: boolean;
  /** Touches rappelées en bas. Par défaut : Échap et Tab. */
  keys?: { key: string; label: string }[];
  /** Accent du serveur, sinon celui des tokens */
  accent?: string;
  className?: string;
  children: React.ReactNode;
}

const isTyping = () => {
  const el = document.activeElement as HTMLElement | null;
  return !!el && (el.tagName === 'INPUT' || el.tagName === 'TEXTAREA' || el.tagName === 'SELECT' || el.isContentEditable);
};

const resourceName = () => (window as any).GetParentResourceName?.() || 'voltre-core';

const requestGameBlur = (id: string, active: boolean) => {
  fetch(`https://${resourceName()}/vt:tabletBlur`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ id, active }),
  }).catch(() => {});
};

let tabletCounter = 0;

const TabletShell: React.FC<TabletShellProps> = ({
  apps, active, onSelect, logo, logoIcon, eyebrow, title, headerRight, hiding, keys, accent, className = '', children,
}) => {
  const [blurId] = useState(() => `tablet-${++tabletCounter}`);
  useEffect(() => {
    const id = blurId;
    requestGameBlur(id, !hiding);
    return () => requestGameBlur(id, false);
  }, [blurId, hiding]);

  useEffect(() => {
    if (hiding || apps.length < 2) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.key !== 'Tab' || isTyping()) return;
      e.preventDefault();
      const i = Math.max(0, apps.findIndex(a => a.id === active));
      const next = apps[(i + (e.shiftKey ? apps.length - 1 : 1)) % apps.length];
      onSelect(next.id);
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [apps, active, onSelect, hiding]);

  const shownKeys = keys ?? [
    { key: 'Échap', label: 'Fermer' },
    ...(apps.length > 1 ? [{ key: 'Tab', label: 'Section suivante' }] : []),
  ];

  return (
    <div
      className={`vt-tablet ${hiding ? 'vt-tablet-hiding' : ''} ${className}`}
      style={accent ? ({ '--vt-accent': accent, '--vt-on-accent': onAccent(accent) } as React.CSSProperties) : undefined}
    >
      <nav className="vt-tablet-rail">
        {logo
          ? <img className="vt-tablet-logo" src={logo} alt="" draggable={false} onError={(e) => { (e.currentTarget as HTMLImageElement).style.display = 'none'; }} />
          : logoIcon && <span className="vt-tablet-logo vt-tablet-logo-icon"><Icon name={logoIcon} /></span>}
        <div className="vt-tablet-apps">
          {apps.map(app => (
            <button
              key={app.id}
              type="button"
              className={`vt-tablet-app ${app.id === active ? 'active' : ''}`}
              onClick={() => onSelect(app.id)}
            >
              <Icon name={app.icon} />
              <span>{app.label}</span>
              {!!app.count && <b className="vt-tablet-app-count">{app.count > 99 ? '99+' : app.count}</b>}
            </button>
          ))}
        </div>
      </nav>

      <main className="vt-tablet-main">
        <header className="vt-tablet-header">
          <div className="vt-tablet-heading">
            {eyebrow && <div className="vt-tablet-eyebrow">{eyebrow}</div>}
            <h1 className="vt-tablet-title">{title}</h1>
          </div>
          {headerRight && <div className="vt-tablet-header-right">{headerRight}</div>}
        </header>

        {/* key : l'entrée rejoue à chaque changement de section, pas à chaque mise à jour */}
        <div className="vt-tablet-content" key={active}>{children}</div>

        {shownKeys.length > 0 && (
          <footer className="vt-tablet-keys">
            {shownKeys.map(k => (
              <span key={k.key} className="vt-tablet-keyhint"><KeyCap>{k.key}</KeyCap>{k.label}</span>
            ))}
          </footer>
        )}
      </main>
    </div>
  );
};

/** Texte lisible posé sur l'accent : foncé sur une couleur claire, blanc sur une couleur sombre (marque bleu nuit…) */
function onAccent(color: string): string {
  const m = /^#?([0-9a-f]{3}|[0-9a-f]{6})$/i.exec(color.trim());
  if (!m) return '#041220';
  const h = m[1].length === 3 ? m[1].split('').map((c) => c + c).join('') : m[1];
  const lin = (i: number) => {
    const v = parseInt(h.slice(i, i + 2), 16) / 255;
    return v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4;
  };
  const l = 0.2126 * lin(0) + 0.7152 * lin(2) + 0.0722 * lin(4);
  return l > 0.18 ? '#041220' : '#ffffff';
}

export default TabletShell;
