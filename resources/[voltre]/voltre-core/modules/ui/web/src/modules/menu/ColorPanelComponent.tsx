import { useState } from 'react'
import { MenuItem } from './types'
import { gtaText } from './gtaText'

interface ColorPanelProps {
  item: MenuItem
  index: number
  primaryColor?: string
  serverLuaColor?: string
}


const ColorPanelComponent = ({ item, index }: ColorPanelProps) => {
  const [color, setColor] = useState(item.currentColor || { r: 255, g: 255, b: 255 })

  const handleColorChange = (component: 'r' | 'g' | 'b', value: number) => {
    const newColor = { ...color, [component]: value }
    setColor(newColor)
    
    fetch(`https://${(window as any).GetParentResourceName?.() || 'nui-frame-test'}/panelChanged`, {
      method: 'POST',
      body: JSON.stringify({ type: 'color', color: newColor })
    })
  }

  return (
    <div key={`colorpanel-${index}`} className="vt-menu-card">
      {item.label && <div className="vt-menu-card-title">{gtaText(item.label)}</div>}

      {/* Aperçu de la couleur choisie */}
      <div className="vt-menu-color-preview" style={{ backgroundColor: `rgb(${color.r}, ${color.g}, ${color.b})` }} />

      {/* Curseurs R, V, B : le dégradé de chaque piste montre la couleur obtenue */}
      <div className="vt-menu-color-sliders">
        {(['r', 'g', 'b'] as const).map((component) => (
          <div key={component} className="vt-menu-color-slider">
            <div className="vt-menu-color-head">
              <span>{component === 'r' ? 'Rouge' : component === 'g' ? 'Vert' : 'Bleu'}</span>
              <span>{color[component]}</span>
            </div>
            <input
              type="range"
              min="0"
              max="255"
              value={color[component]}
              onChange={(e) => handleColorChange(component, parseInt(e.target.value))}
              className="vt-menu-range"
              style={{
                background: `linear-gradient(to right, 
                  ${component === 'r' ? 'rgb(0,0,0)' : `rgb(0,${color.g},${color.b})`}, 
                  ${component === 'r' ? `rgb(255,${color.g},${color.b})` : component === 'g' ? `rgb(${color.r},255,${color.b})` : `rgb(${color.r},${color.g},255)`})`
              }}
            />
          </div>
        ))}
      </div>
    </div>
  )
}

export default ColorPanelComponent
