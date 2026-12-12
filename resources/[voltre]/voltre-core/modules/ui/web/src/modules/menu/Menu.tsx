import React, { useState, useEffect, useRef } from 'react'
import './index.css'
import MenuHeader from './MenuHeader'
import MenuItem from './MenuItem'
import ColorPanelComponent from './ColorPanelComponent'
import GridPanelComponent from './GridPanelComponent'
import ImagePanelComponent from './ImagePanelComponent'
import ImageSelectorComponent from './ImageSelectorComponent'
import { MenuProps } from './types'
import { Icon, KeyCap } from '@/kit'
import { gtaText } from './gtaText'
import './MenuV3.css'
import { hudPositionManager } from '../../utils/hudPositionManager'
import { applyAnchorPosition } from '../../utils/anchorPositioning'

// Description : couleurs GTA (voir gtaText) et retours à la ligne "\\n" venus du Lua
const parseDescription = (text: string | null | undefined): JSX.Element[] => {
  if (!text || typeof text !== 'string') {
    return [<span key="0">{String(text || '')}</span>]
  }
  const lines = text.split('\\n')
  return lines.map((line, lineIndex) => (
    <span key={lineIndex}>
      {gtaText(line)}
      {lineIndex < lines.length - 1 && <br />}
    </span>
  ))
}

// Hauteurs (en --vt-u) d'une ligne et d'un séparateur, pour limiter la liste à maxVisibleItems
const ROW_U = 40
const SEPARATOR_U = 30
const SIDE_PANEL_TYPES = ['info', 'infopanel', 'colorpanel', 'gridpanel', 'imagepanel', 'imageselector']

export default function Menu({
  title,
  subtitle,
  items,
  selectedIndex,
  position,
  previewImage,
  maxVisibleItems = 10,
  primaryColor = '#c0c0c0',
  serverLuaColor = '~b~',
  previewMode = false,
  previewPosition = null,
  hudEditorOpen = false,
  isHiding = false,
  transition = null
}: MenuProps & { previewMode?: boolean; previewPosition?: { x: number; y: number } | null; hudEditorOpen?: boolean; isHiding?: boolean; transition?: 'forward' | 'back' | null }) {
  
  // Compteur pour forcer le re-mount du wrapper animé lors des transitions
  const [transitionKey, setTransitionKey] = useState(0)
  useEffect(() => {
    if (transition) {
      setTransitionKey(prev => prev + 1)
    }
  }, [title, subtitle, transition])
  
  const displayTitle = previewMode ? 'Menu' : title;
  const displaySubtitle = previewMode ? 'Exemple de menu' : subtitle;
  const displayItems = previewMode ? [
    { type: 'button' as const, label: 'Action rapide', description: 'Effectuer une action' },
    { type: 'button' as const, label: 'Inventaire', description: 'Ouvrir l\'inventaire' },
    { type: 'list' as const, label: 'Véhicule', items: ['Sortir', 'Ranger', 'Réparer'], value: 0 },
    { type: 'checkbox' as const, label: 'Notifications', checked: true },
    { type: 'separator' as const, label: 'Section suivante' },
    { type: 'button' as const, label: 'Téléphone', description: 'Ouvrir le téléphone' },
    { type: 'slider' as const, label: 'Volume', value: 75, min: 0, max: 100 },
    { type: 'button' as const, label: 'GPS', description: 'Définir un point' },
    { type: 'list' as const, label: 'Animation', items: ['Saluer', 'Danser', 'S\'asseoir'], value: 1 },
    { type: 'separator' as const, label: 'Section suivante' },
    { type: 'button' as const, label: 'Paramètres', description: 'Configuration' },
    { type: 'checkbox' as const, label: 'Mode discret', checked: false },
    { type: 'button' as const, label: 'Déconnexion', description: 'Quitter le serveur' }
  ] : items;

  const containerRef = useRef<HTMLDivElement>(null)
  const itemsRef = useRef<HTMLDivElement>(null)
  
  // Apply primary color as CSS variable
  useEffect(() => {
    if (containerRef.current) {
      containerRef.current.style.setProperty('--primary', primaryColor);
      containerRef.current.style.setProperty('--primary-light', primaryColor);
    } else {
      console.warn('[Menu] containerRef.current is null, cannot set CSS variables');
    }
  }, [primaryColor]);
  
  // Load saved position from HUD editor
  const [actualPosition, setActualPosition] = useState<any>(position)
  
  useEffect(() => {
    if (previewMode) return
    
    // Wait for HUD Position Manager to be ready
    hudPositionManager.onReady(() => {
      const savedPos = hudPositionManager.getPosition('menu')
      if (savedPos) {
        setActualPosition(savedPos)
      }
    })
  }, [previewMode, position])

  // Calculer le nombre d'items à afficher (incluant separators) pour avoir maxVisibleItems sélectionnables
  const selectableItems = displayItems.filter(item => item.type !== 'separator' && item.type !== 'info' && item.type !== 'infopanel')
  const displayItemsList = displayItems.filter(item => item.type !== 'info' && item.type !== 'infopanel')
  
  // Calculer l'index réel parmi les items sélectionnables uniquement
  const selectableIndex = displayItems.slice(0, selectedIndex + 1).filter(item => 
    item.type !== 'separator' && item.type !== 'info' && item.type !== 'infopanel'
  ).length
  
  // Calculer la hauteur max basée sur le nombre d'items sélectionnables
  // Si on a <= maxVisibleItems sélectionnables, pas de limite de hauteur (afficher tout)
  // Sinon, additionner la hauteur des lignes jusqu'à maxVisibleItems sélectionnables
  let maxHeightU: number | undefined
  if (selectableItems.length > maxVisibleItems) {
    let selectableCount = 0
    let heightU = 0
    for (const item of displayItemsList) {
      if (SIDE_PANEL_TYPES.includes(item.type)) continue
      if (item.type === 'separator') {
        heightU += SEPARATOR_U
      } else {
        heightU += ROW_U
        selectableCount++
        if (selectableCount >= maxVisibleItems) break
      }
    }
    maxHeightU = heightU
  }

  // Extraire les items Info et InfoPanel pour le panneau séparé
  const infoItems = displayItems.filter(item => item.type === 'info')
  const infoPanelItems = displayItems.filter(item => item.type === 'infopanel')
  
  // Extraire les panels interactifs pour le panneau séparé
  const colorPanelItems = displayItems.filter(item => item.type === 'colorpanel')
  const gridPanelItems = displayItems.filter(item => item.type === 'gridpanel')
  const imagePanelItems = displayItems.filter(item => item.type === 'imagepanel')
  const imageSelectorItems = displayItems.filter(item => item.type === 'imageselector')

  useEffect(() => {
    if (itemsRef.current) {
      const selectedElement = itemsRef.current.children[selectedIndex] as HTMLElement
      if (selectedElement) {
        const container = itemsRef.current
        const containerRect = container.getBoundingClientRect()
        const elementRect = selectedElement.getBoundingClientRect()
        
        // Calculer la position de scroll nécessaire
        const elementTop = elementRect.top - containerRect.top + container.scrollTop
        const elementBottom = elementTop + elementRect.height
        const containerScrollTop = container.scrollTop
        const containerHeight = container.clientHeight
        
        // Calculer la position de scroll optimale
        let targetScrollTop = containerScrollTop
        
        if (elementTop < containerScrollTop) {
          // Élément au-dessus de la zone visible
          targetScrollTop = elementTop
        } else if (elementBottom > containerScrollTop + containerHeight) {
          // Élément en-dessous de la zone visible
          targetScrollTop = elementBottom - containerHeight
        }
        
        // Scroll smooth avec scrollTo au lieu de scrollIntoView
        container.scrollTo({
          top: targetScrollTop,
          behavior: 'smooth'
        })
      }
    } 
  }, [selectedIndex])

  // Valeur d'une ligne de panneau d'informations : vrai/faux, jauge (72% ou 3/10), liste ou texte
  const renderPanelValue = (value: unknown) => {
    const text = String(value)
    if (text === 'true') return <Icon name="check_circle" className="vt-menu-info-yes" />
    if (text === 'false') return <Icon name="cancel" className="vt-menu-info-no" />
    if (typeof value === 'string' && value.includes('%')) {
      return (
        <div className="vt-menu-info-gauge">
          <div className="vt-menu-gauge-track"><span style={{ width: value }} /></div>
          <span>{value}</span>
        </div>
      )
    }
    if (typeof value === 'string' && value.includes('/')) {
      const [cur, max] = value.split('/')
      return (
        <div className="vt-menu-info-gauge">
          <div className="vt-menu-gauge-track"><span style={{ width: `${(parseInt(cur) / parseInt(max)) * 100}%` }} /></div>
          <span>{value}</span>
        </div>
      )
    }
    if (Array.isArray(value)) {
      return (
        <div className="vt-menu-info-list">
          {value.map((listItem, listIdx) => <span key={listIdx}>{gtaText(String(listItem))}</span>)}
        </div>
      )
    }
    return <span>{gtaText(String(value ?? ''))}</span>
  }

  return (
    <div
      className="rageui-menu-container rageui-v3"
      style={{
        display: (hudEditorOpen && !previewMode) ? 'none' : undefined,
        ...(previewMode ? {
          position: 'relative',
          left: 0,
          top: 0
        } : actualPosition?.anchor ? applyAnchorPosition({
          anchor: actualPosition.anchor,
          position: { x: actualPosition.x, y: actualPosition.y }
        }) : {})
      }}
    >
      {/* Menu Principal */}
      <div
        key={transitionKey}
        ref={containerRef}
        className={`vt-menu-main ${isHiding ? 'animate-fade-out' : transition ? `menu-transition-${transition}` : 'animate-fade-in'}`}
      >
        <div className="vt-menu-panel">
          {/* Header */}
          <MenuHeader
            title={displayTitle}
            subtitle={displaySubtitle}
            pageInfo={`${selectableIndex} / ${selectableItems.length}`}
          />

          {/* Items Container */}
          <div
            ref={itemsRef}
            className="vt-menu-items pointer-events-none select-none"
            style={maxHeightU ? { maxHeight: `calc(var(--vt-u) * ${maxHeightU})` } : undefined}
            onClick={(e) => e.stopPropagation()}
            onMouseDown={(e) => e.preventDefault()}
            onMouseMove={(e) => e.stopPropagation()}
            onMouseEnter={(e) => e.stopPropagation()}
            onMouseLeave={(e) => e.stopPropagation()}
            onWheel={(e) => e.preventDefault()}
            onScroll={(e) => e.preventDefault()}
          >
            {displayItems.map((item, index) => (
              <MenuItem
                key={index}
                item={item}
                isSelected={index === selectedIndex}
                serverLuaColor={serverLuaColor}
                primaryColor={primaryColor}
              />
            ))}
          </div>
        </div>

        {/* Description */}
        {items[selectedIndex]?.description && (
          <div className="vt-menu-desc">
            {parseDescription(items[selectedIndex].description)}
          </div>
        )}

        {/* Preview Image */}
        {previewImage && (
          <div className="vt-menu-preview">
            <img src={previewImage} alt="" />
          </div>
        )}
      </div>

      {/* Panneau Info et Panels Interactifs à droite */}
      {(infoItems.length > 0 || infoPanelItems.length > 0 || colorPanelItems.length > 0 || gridPanelItems.length > 0 || imagePanelItems.length > 0 || imageSelectorItems.length > 0) && (
        <div className={`vt-menu-side ${isHiding ? 'animate-fade-out' : 'animate-fade-in'}`}>
          {colorPanelItems.map((item, index) => (
            <ColorPanelComponent key={`colorpanel-${index}`} item={item} index={index} primaryColor={primaryColor} serverLuaColor={serverLuaColor} />
          ))}

          {gridPanelItems.map((item, index) => (
            <GridPanelComponent key={`gridpanel-${index}`} item={item} index={index} primaryColor={primaryColor} serverLuaColor={serverLuaColor} />
          ))}

          {imagePanelItems.map((item, index) => (
            <ImagePanelComponent key={`imagepanel-${index}`} item={item} index={index} primaryColor={primaryColor} serverLuaColor={serverLuaColor} />
          ))}

          {imageSelectorItems.map((item, index) => (
            <ImageSelectorComponent key={`imageselector-${index}`} item={item} index={index} primaryColor={primaryColor} serverLuaColor={serverLuaColor} />
          ))}

          {/* InfoPanel items */}
          {infoPanelItems.map((item, index) => (
            <div key={`infopanel-${index}`} className="vt-menu-card">
              {item.label && <div className="vt-menu-card-title">{gtaText(item.label)}</div>}
              {item.panelItems && (
                <div className="vt-menu-info-rows">
                  {item.panelItems.map((panelItem, idx) => {
                    const hasKey = panelItem.key && panelItem.key.trim() !== ''
                    const hasValue = panelItem.value !== undefined && panelItem.value !== null && String(panelItem.value).trim() !== ''
                    return (
                      <div key={`panel-item-${idx}`} className="vt-menu-info-row">
                        <span className="vt-menu-info-label">{gtaText(panelItem.label)}</span>
                        {hasKey && <KeyCap>{panelItem.key}</KeyCap>}
                        {hasValue && <div className="vt-menu-info-value">{renderPanelValue(panelItem.value)}</div>}
                      </div>
                    )
                  })}
                </div>
              )}
            </div>
          ))}

          {/* Info items */}
          {infoItems.map((item, index) => (
            <div key={`info-${index}`} className="vt-menu-card">
              {item.label && <div className="vt-menu-card-title">{gtaText(item.label)}</div>}
              {item.leftItems && item.rightItems && (
                <div className="vt-menu-info-rows">
                  {item.leftItems.map((leftItem, idx) => (
                    <div key={`info-row-${idx}`} className="vt-menu-info-row">
                      <span className="vt-menu-info-label">{gtaText(leftItem)}</span>
                      <div className="vt-menu-info-value">{renderPanelValue(item.rightItems?.[idx])}</div>
                    </div>
                  ))}
                </div>
              )}
            </div>
          ))}
        </div>
      )}
    </div>
  )
}
