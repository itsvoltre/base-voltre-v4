import { useState } from 'react'
import { MenuItem } from './types'
import { gtaText } from './gtaText'

interface GridPanelProps {
  item: MenuItem
  index: number
  primaryColor?: string
  serverLuaColor?: string
}


const GridPanelComponent = ({ item, index }: GridPanelProps) => {
  const [gridPos, setGridPos] = useState({ 
    x: item.currentX || 0.5, 
    y: item.currentY || 0.5 
  })
  const [isDragging, setIsDragging] = useState(false)

  const handleGridClick = (e: React.MouseEvent<HTMLDivElement>) => {
    const rect = e.currentTarget.getBoundingClientRect()
    const x = (e.clientX - rect.left) / rect.width
    const y = (e.clientY - rect.top) / rect.height
    const newPos = { x: Math.max(0, Math.min(1, x)), y: Math.max(0, Math.min(1, y)) }
    setGridPos(newPos)
    
    fetch(`https://${(window as any).GetParentResourceName?.() || 'nui-frame-test'}/panelChanged`, {
      method: 'POST',
      body: JSON.stringify({ type: 'grid', x: newPos.x, y: newPos.y })
    })
  }

  const handleGridDrag = (e: React.MouseEvent<HTMLDivElement>) => {
    if (!isDragging) return
    const rect = e.currentTarget.getBoundingClientRect()
    const x = (e.clientX - rect.left) / rect.width
    const y = (e.clientY - rect.top) / rect.height
    const newPos = { x: Math.max(0, Math.min(1, x)), y: Math.max(0, Math.min(1, y)) }
    setGridPos(newPos)
    
    fetch(`https://${(window as any).GetParentResourceName?.() || 'nui-frame-test'}/panelChanged`, {
      method: 'POST',
      body: JSON.stringify({ type: 'grid', x: newPos.x, y: newPos.y })
    })
  }

  return (
    <div key={`gridpanel-${index}`} className="vt-menu-card">
      {item.label && <div className="vt-menu-card-title">{gtaText(item.label)}</div>}

      {/* Grille : cliquer ou glisser pour placer le point */}
      <div
        className="vt-menu-grid"
        onClick={handleGridClick}
        onMouseDown={() => setIsDragging(true)}
        onMouseUp={() => setIsDragging(false)}
        onMouseLeave={() => setIsDragging(false)}
        onMouseMove={handleGridDrag}
      >
        <div className="vt-menu-grid-axis vt-menu-grid-axis-h" style={{ top: `${gridPos.y * 100}%` }} />
        <div className="vt-menu-grid-axis vt-menu-grid-axis-v" style={{ left: `${gridPos.x * 100}%` }} />
        <div className="vt-menu-grid-dot" style={{ left: `${gridPos.x * 100}%`, top: `${gridPos.y * 100}%` }} />
      </div>

      <div className="vt-menu-grid-labels">
        <span>{item.labelX || 'X'} <b>{(gridPos.x * 100).toFixed(0)} %</b></span>
        <span>{item.labelY || 'Y'} <b>{(gridPos.y * 100).toFixed(0)} %</b></span>
      </div>
    </div>
  )
}

export default GridPanelComponent
