import React, { useEffect, useState, useRef } from 'react';
import { NotificationData } from './types';
import { Icon, KeyCap } from '@/kit';
import './NotificationsV3.css';

// Icône Material par type : le type se lit à l'icône, pas à la couleur
// (seule l'erreur garde un rouge discret, sur l'icône et la barre de temps).
const THEME_ICONS: Record<string, string> = {
  success: 'check_circle',
  error: 'error',
  warning: 'warning',
  info: 'info',
  default: 'notifications',
};

interface NotificationProps {
  data: NotificationData;
  primaryColor: string;
  serverColor?: string;
  serverLuaColor?: string;
  onRemove: (id: string) => void;
  onStack?: (id: string) => void;
  onRestartTimeout?: (id: string) => void;
  stackCount?: number;
  isBottom: boolean;
  /**
   * Mode "compact" déclenché quand une interface majeure (inventaire,
   * tablette, …) est ouverte : style + dimensions adaptés pour ne pas
   * gêner visuellement l'UI principale, tout en restant lisible.
   */
  compactMode?: boolean;
}

const Notification: React.FC<NotificationProps> = ({
  data,
  primaryColor,
  serverColor,
  serverLuaColor,
  onRemove,
  onStack,
  onRestartTimeout,
  stackCount = 1,
  isBottom,
  compactMode = false
}) => {
  const [isActive, setIsActive] = useState(false);
  const [isHiding, setIsHiding] = useState(false);
  const [isFlashing, setIsFlashing] = useState(false);
  const timeoutRef = useRef<number | null>(null);
  const prevStackCount = useRef(stackCount);

  // Codes couleur GTA : le rouge (~r~) reste rouge discret, le gris estompe,
  // les autres couleurs ne colorent plus et mettent seulement en gras.
  // Le texte vient du Lua : on garde le rendu HTML d'origine (retours à la ligne).
  const parseGTAColors = (text: string): JSX.Element[] => {
    if (!text || typeof text !== 'string') {
      return [<span key="0">{String(text || '')}</span>];
    }
    const parts = text.split(/(~[a-z]~)/gi);
    const elements: JSX.Element[] = [];
    let cls = '';
    let isBold = false;

    parts.forEach((part, index) => {
      const code = part.toLowerCase();
      if (/^~[a-z]~$/.test(code)) {
        if (code === '~r~') cls = 'vt-notif-danger';
        else if (code === '~c~' || code === '~m~') cls = 'vt-notif-dim';
        else if (code === '~h~') isBold = true;
        else if (code === '~s~' || code === '~n~') { cls = ''; isBold = false; }
        else cls = 'vt-notif-strong';
      } else if (part) {
        elements.push(
          <span
            key={index}
            className={[cls, isBold ? 'vt-notif-strong' : ''].filter(Boolean).join(' ') || undefined}
            dangerouslySetInnerHTML={{ __html: part.replace(/\n/g, '<br />') }}
          />
        );
      }
    });

    return elements;
  };

  useEffect(() => {
    setIsActive(true);

    if (!data.pin_id && data.timeout) {
      timeoutRef.current = window.setTimeout(() => {
        handleHide();
      }, data.timeout);
    }

    return () => {
      if (timeoutRef.current) {
        clearTimeout(timeoutRef.current);
      }
    };
  }, [data.pin_id, data.timeout]);

  useEffect(() => {
    if (stackCount > prevStackCount.current && !data.pin_id && data.timeout) {
      // Clear existing timeout
      if (timeoutRef.current) {
        clearTimeout(timeoutRef.current);
      }
      // Restart timeout
      timeoutRef.current = window.setTimeout(() => {
        handleHide();
      }, data.timeout);
      
      // Flash animation to show timeout reset
      setIsFlashing(true);
      setTimeout(() => setIsFlashing(false), 300);
      
      if (onRestartTimeout) {
        onRestartTimeout(data.id);
      }
    }
    prevStackCount.current = stackCount;
  }, [stackCount, data.pin_id, data.timeout, data.id, onRestartTimeout]);

  const handleHide = () => {
    setIsHiding(true);
    setIsActive(false);
    
    setTimeout(() => {
      onRemove(data.id);
    }, 800);
  };

  const handleAccept = () => {
    fetch(`https://${(window as any).GetParentResourceName?.() || 'nui-frame-test'}/notificationResponse`, {
      method: 'POST',
      body: JSON.stringify({ 
        id: data.id,
        response: 'accept'
      })
    });
    handleHide();
  };

  const handleRefuse = () => {
    fetch(`https://${(window as any).GetParentResourceName?.() || 'nui-frame-test'}/notificationResponse`, {
      method: 'POST',
      body: JSON.stringify({ 
        id: data.id,
        response: 'refuse'
      })
    });
    handleHide();
  };

  const theme = data.theme || 'default';
  const isError = theme === 'error';
  const themeIcon = THEME_ICONS[theme] || THEME_ICONS.default;

  // Pastille : l'image envoyée par le Lua (logo du serveur…), sinon l'icône du type
  const renderBadge = () => (
    <div className={`vt-notif-badge ${data.icon ? 'has-image' : ''}`}>
      {data.icon ? <img src={data.icon} alt="" /> : <Icon name={themeIcon} />}
    </div>
  );

  const classes = [
    'vt-notif',
    `vt-notif-${data.type}`,
    isError ? 'is-error' : '',
    compactMode ? 'is-compact' : '',
    isActive ? 'is-active' : '',
    isHiding ? 'is-hiding' : '',
    isFlashing ? 'is-flashing' : '',
    isBottom ? 'from-bottom' : 'from-top',
  ].filter(Boolean).join(' ');

  return (
    <div className={classes}>
      {/* Pinned indicator */}
      {data.pin_id && <Icon name="keep" className="vt-notif-pin" />}

      {/* Stack count */}
      {stackCount > 1 && <div className="vt-notif-stack">×{stackCount}</div>}

      <div className="vt-notif-body">
        {renderBadge()}
        <div className="vt-notif-text">
          {/* Titre (notification avancée ou à accepter) */}
          {data.type !== 'standard' && (data.title || data.subject) && !(compactMode && data.type === 'accept') && (
            <div className="vt-notif-title">
              {data.title && <span>{parseGTAColors(data.title)}</span>}
              {data.subject && <span className="vt-notif-subject">{parseGTAColors(data.subject)}</span>}
            </div>
          )}
          <div className="vt-notif-message">{parseGTAColors(data.message)}</div>
        </div>
      </div>

      {/* Accept notification : Accepter (E) en principal, Refuser (Y) en secondaire */}
      {data.type === 'accept' && (
        <div className="vt-notif-actions">
          <button className="vt-btn vt-btn-primary vt-notif-btn" onClick={handleAccept}>
            <KeyCap>E</KeyCap>
            <span>Accepter</span>
          </button>
          <button className="vt-btn vt-notif-btn" onClick={handleRefuse}>
            <KeyCap>Y</KeyCap>
            <span>Refuser</span>
          </button>
        </div>
      )}

      {/* Barre de temps, posée en bas de la notification */}
      {data.progress && (
        <div className="vt-notif-progress">
          <div
            className="animate-progress"
            style={{ animationDuration: `${data.timeout}ms` }}
          />
        </div>
      )}
    </div>
  );
};

export default Notification;
