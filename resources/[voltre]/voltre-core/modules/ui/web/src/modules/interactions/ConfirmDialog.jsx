import React, { useState, useEffect } from 'react';
import { KeyCap } from '@/kit';
import './styles/ConfirmDialog.css';
import './styles/InteractionsV3.css';
import { soundManager } from '@core/SoundManager';
import { hudPositionManager } from '../../utils/hudPositionManager';
import { applyAnchorPosition } from '../../utils/anchorPositioning';

function ConfirmDialog({ visible, data, onClose, serverConfig, primaryColor, previewMode = false, previewPosition = null, hudEditorOpen = false }) {
  
  const [actualPosition, setActualPosition] = useState(null);
  
  // Load saved position
  useEffect(() => {
    if (previewMode) return;
    
    hudPositionManager.onReady(() => {
      const savedPos = hudPositionManager.getPosition('confirm_dialog');
      if (savedPos) {
        setActualPosition(savedPos);
      }
    });
  }, [previewMode]);
  const isVisible = previewMode || visible;
  const dialogData = previewMode ? {
    type: 'info',
    title: 'Confirmation',
    message: 'Êtes-vous sûr de vouloir effectuer cette action ?',
    yesLabel: 'Oui',
    noLabel: 'Non'
  } : data;
  useEffect(() => {
    if (!visible || previewMode) return;

    const handleKeyDown = (e) => {
      if (e.key === 'Escape') {
        handleNo();
      } else if (e.key === 'Enter') {
        e.preventDefault();
        handleYes();
      }
    };

    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [visible]);

  const handleYes = () => {
    soundManager.play('success');
    fetch(`https://${GetParentResourceName()}/confirmDialogYes`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({})
    });

    onClose();
  };

  const handleNo = () => {
    soundManager.play('back');
    fetch(`https://${GetParentResourceName()}/confirmDialogNo`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({})
    });

    onClose();
  };

  if (!isVisible || !dialogData) return null;

  // Le type ne colore plus la fenêtre : seul un type « error » (action
  // destructrice) met le bouton de confirmation en rouge, les autres en accent.
  const isDanger = dialogData.type === 'error';

  return (
    <div className={`confirm-dialog-overlay ${isVisible ? 'visible' : 'hiding'}`} style={{
        display: (hudEditorOpen && !previewMode) ? 'none' : undefined,
        ...(previewMode ? {
          position: 'relative',
          left: 0,
          top: 0,
          transform: 'none'
        } : actualPosition?.anchor ? applyAnchorPosition({
          anchor: actualPosition.anchor,
          position: { x: actualPosition.x, y: actualPosition.y }
        }) : {})
      }}>
      <div className="confirm-dialog-container">
        <div className="confirm-dialog-header">
            {serverConfig?.serverIcon && (
              <img src={serverConfig.serverIcon} alt="" className="confirm-dialog-server-icon" />
            )}
            {serverConfig?.serverName && (
              <span className="confirm-dialog-server-name">{serverConfig.serverName}</span>
            )}
        </div>

        <div className="confirm-dialog-content-wrapper">
            <div className="confirm-dialog-title">
              {dialogData.title || 'Confirmation'}
            </div>

            <div className="confirm-dialog-message">
              {dialogData.message || 'Êtes-vous sûr ?'}
            </div>
        </div>

        <div className="confirm-dialog-footer">
            <div className="confirm-dialog-buttons">
              <button
                className="confirm-dialog-button no"
                onClick={previewMode ? undefined : handleNo}
                onMouseEnter={() => !previewMode && soundManager.play('hover')}
                style={previewMode ? { pointerEvents: 'none' } : {}}
              >
                <KeyCap>Échap</KeyCap>
                {dialogData.noLabel || 'Non'}
              </button>
              <button
                className={`confirm-dialog-button yes ${isDanger ? 'danger' : ''}`}
                onClick={previewMode ? undefined : handleYes}
                onMouseEnter={() => !previewMode && soundManager.play('hover')}
                style={previewMode ? { pointerEvents: 'none' } : {}}
              >
                <KeyCap>Entrée</KeyCap>
                {dialogData.yesLabel || 'Oui'}
              </button>
            </div>
        </div>
      </div>
    </div>
  );
}

function GetParentResourceName() {
  return window.GetParentResourceName ? window.GetParentResourceName() : 'voltre-core';
}

export default ConfirmDialog;
