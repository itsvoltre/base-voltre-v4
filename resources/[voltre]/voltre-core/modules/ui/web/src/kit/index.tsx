/**
 * Kit commun Voltre (DA du 11/12/2026, refonte-ui/DA-VOLTRE.md).
 * Toute interface réutilise ces éléments au lieu de refaire les siens.
 * Les tailles passent par --vt-u (1/1920 de l'écran), les couleurs par les tokens.
 */
import React from 'react';
import './tokens.css';
import './kit.css';

/** Icône Material Symbols Rounded, version pleine. `name` = nom de l'icône (ex. "home", "backpack"). */
interface IconProps extends React.HTMLAttributes<HTMLSpanElement> { name: string; size?: number }
export const Icon: React.FC<IconProps> = ({ name, size, className = '', style, ...rest }) => (
  <span
    className={`vt-icon ${className}`}
    style={size ? { fontSize: `calc(var(--vt-u) * ${size})`, ...style } : style}
    aria-hidden="true"
    {...rest}
  >
    {name}
  </span>
);

/** Touche affichée. Jamais "[E]" en texte : toujours ce composant. */
export const KeyCap: React.FC<{ children: React.ReactNode }> = ({ children }) => <span className="vt-key">{children}</span>;

interface ButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  primary?: boolean;
  grow?: boolean;
  icon?: string;
  keyHint?: string;
}

/** Bouton : `primary` = accent (une action principale par écran). */
export const Button: React.FC<ButtonProps> = ({ primary, grow, icon, keyHint, className = '', children, ...rest }) => (
  <button
    type="button"
    className={`vt-btn ${primary ? 'vt-btn-primary' : ''} ${grow ? 'vt-btn-grow' : ''} ${className}`}
    {...rest}
  >
    {keyHint && <KeyCap>{keyHint}</KeyCap>}
    {icon && <Icon name={icon} />}
    {children !== undefined && <span>{children}</span>}
  </button>
);

/** Jauge horizontale, `value` entre 0 et 1. */
export const Bar: React.FC<{ value: number; className?: string }> = ({ value, className = '' }) => (
  <div className={`vt-bar ${className}`}>
    <span style={{ width: `${Math.max(0, Math.min(1, value)) * 100}%` }} />
  </div>
);

/** Échelle de l'écran par rapport au 1080p (1920 × 1080), comme --vt-u.
 *  Sert à mettre à l'échelle (zoom) un contenu ancien encore écrit en px. */
export function useScreenScale(): number {
  const read = () => Math.min(window.innerWidth / 1920, window.innerHeight / 1080) || 1;
  const [scale, setScale] = React.useState(read);
  React.useEffect(() => {
    const onResize = () => setScale(read());
    window.addEventListener('resize', onResize);
    return () => window.removeEventListener('resize', onResize);
  }, []);
  return scale;
}
