import { gtaText } from './gtaText'

interface MenuHeaderProps {
  title?: string
  subtitle: string
  pageInfo?: string
}

/* En-tête du menu latéral : la bannière du serveur garde sa place en haut,
   puis le sous-titre et la position dans la liste (styles dans MenuV3.css). */
const MenuHeader = ({ subtitle, pageInfo }: MenuHeaderProps) => {
  return (
    <div className="vt-menu-header">
      {/* Bannière PNG */}
      <div className="vt-menu-banner">
        <img src="./assets/img/banniere.png" alt="" />
      </div>

      {/* Sous-titre */}
      {subtitle && (
        <div className="vt-menu-subtitle">
          <span className="vt-menu-subtitle-text">{gtaText(subtitle)}</span>
          {pageInfo && <span className="vt-menu-count">{pageInfo}</span>}
        </div>
      )}
    </div>
  )
}

export default MenuHeader
