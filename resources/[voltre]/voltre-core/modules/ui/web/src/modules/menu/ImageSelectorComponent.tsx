import { useState } from 'react'
import { MenuItem } from './types'
import { Icon } from '@/kit'
import { gtaText } from './gtaText'

interface ImageSelectorProps {
  item: MenuItem
  index: number
  primaryColor?: string
  serverLuaColor?: string
}


const ImageSelectorComponent = ({ item, index }: ImageSelectorProps) => {
  const [selectedIdx, setSelectedIdx] = useState(item.selectedIndex || 0)
  const images = item.images || []
  const columns = item.columns || 3

  const handleImageClick = (idx: number) => {
    setSelectedIdx(idx)
    
    fetch(`https://${(window as any).GetParentResourceName?.() || 'nui-frame-test'}/panelChanged`, {
      method: 'POST',
      body: JSON.stringify({ 
        type: 'imageselector', 
        index: idx,
        image: images[idx]
      })
    })
  }

  return (
    <div key={`imageselector-${index}`} className="vt-menu-card">
      {item.label && <div className="vt-menu-card-title">{gtaText(item.label)}</div>}

      {/* Grille d'images : l'image choisie porte une pastille accent, les autres sont estompées */}
      <div className="vt-menu-picker" style={{ gridTemplateColumns: `repeat(${columns}, 1fr)` }}>
        {images.map((img, idx) => (
          <div
            key={idx}
            className={`vt-menu-picker-cell ${selectedIdx === idx ? 'is-selected' : ''}`}
            onClick={() => handleImageClick(idx)}
          >
            <img src={img.url} alt="" />
            {selectedIdx === idx && <Icon name="check" className="vt-menu-picker-badge" />}
            {img.label && <span className="vt-menu-picker-label">{img.label}</span>}
          </div>
        ))}
      </div>
    </div>
  )
}

export default ImageSelectorComponent
