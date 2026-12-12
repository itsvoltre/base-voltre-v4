import { MenuItem } from './types'
import { gtaText } from './gtaText'

interface ImagePanelProps {
  item: MenuItem
  index: number
  primaryColor?: string
  serverLuaColor?: string
}


const ImagePanelComponent = ({ item, index }: ImagePanelProps) => {
  const handleImageClick = () => {
    if (item.clickable) {
      fetch(`https://${(window as any).GetParentResourceName?.() || 'nui-frame-test'}/panelChanged`, {
        method: 'POST',
        body: JSON.stringify({ type: 'image', action: 'click' })
      })
    }
  }

  return (
    <div key={`imagepanel-${index}`} className="vt-menu-card">
      {item.label && <div className="vt-menu-card-title">{gtaText(item.label)}</div>}

      {/* Image, sans cadre ; cliquable si le Lua le demande */}
      <div
        className={`vt-menu-image ${item.clickable ? 'is-clickable' : ''}`}
        style={{ height: `calc(var(--vt-u) * ${item.height || 200})` }}
        onClick={handleImageClick}
      >
        {item.imageUrl ? (
          <img src={item.imageUrl} alt="" />
        ) : (
          <div className="vt-menu-image-empty">Aucune image</div>
        )}
      </div>
    </div>
  )
}

export default ImagePanelComponent
