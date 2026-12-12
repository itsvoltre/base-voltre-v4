import { MenuItem } from './types'
import { Icon } from '@/kit'
import { gtaText } from './gtaText'

interface MenuItemProps {
  item: MenuItem
  isSelected: boolean
  index?: number
  serverLuaColor?: string
  primaryColor?: string
}

/*
 * Ligne du menu latéral (DA Voltre, styles dans MenuV3.css).
 * La ligne choisie prend l'accent (texte en --vt-on-accent), les autres restent
 * neutres. Les jauges (curseur, pourcentage) se remplissent en accent.
 */
const MenuItemComponent = ({ item, isSelected }: MenuItemProps) => {
  const isDisabled = item.enabled === false

  // En-tête d'un groupe repliable : se lit comme un titre de section,
  // mais se choisit au clavier comme une ligne.
  if (item.type === 'collapsible' && (item as any)._isHeader) {
    const isExpanded = !item.collapsed
    return (
      <div className={`vt-menu-row vt-menu-group ${isSelected ? 'is-selected' : ''}`}>
        <Icon name={isExpanded ? 'expand_more' : 'chevron_right'} className="vt-menu-chevron" />
        <span className="vt-menu-label">{gtaText(item.label)}</span>
      </div>
    )
  }

  // Séparateur : un libellé de section, sans ligne
  if (item.type === 'separator') {
    return (
      <div className="vt-menu-separator">
        {item.label && <span>{gtaText(item.label)}</span>}
      </div>
    )
  }

  // Panneaux d'information et panneaux interactifs : affichés à droite par Menu.tsx
  if (item.type === 'info' || item.type === 'infopanel' || item.type === 'colorpanel' || item.type === 'gridpanel' || item.type === 'imagepanel' || item.type === 'imageselector') {
    return <div style={{ display: 'none' }} />
  }

  const isInsideCollapsible = (item as any)._isCollapsibleChild

  const classes = [
    'vt-menu-row',
    isSelected ? 'is-selected' : '',
    isDisabled ? 'is-disabled' : '',
    isInsideCollapsible ? 'is-child' : '',
  ].filter(Boolean).join(' ')

  return (
    <div className={classes}>
      <span className="vt-menu-label">{gtaText(item.label)}</span>

      <div className="vt-menu-right">
        {/* Bouton : libellé à droite (sauf une simple flèche) puis chevron */}
        {item.type === 'button' && item.rightLabel && item.rightLabel !== '→' && (
          <span className="vt-menu-right-label">{gtaText(item.rightLabel)}</span>
        )}
        {item.type === 'button' && (
          <Icon name="chevron_right" className="vt-menu-chevron" />
        )}

        {/* Liste : ‹ valeur › */}
        {item.type === 'list' && item.items && (
          <div className="vt-menu-list-value">
            <Icon name="chevron_left" className="vt-menu-chevron" />
            <span>{gtaText(item.items[(item.value as number) - 1] || item.items[0])}</span>
            <Icon name="chevron_right" className="vt-menu-chevron" />
          </div>
        )}

        {/* Case à cocher */}
        {item.type === 'checkbox' && (
          <Icon
            name={item.checked ? 'check_box' : 'check_box_outline_blank'}
            className={`vt-menu-check ${item.checked ? 'is-checked' : ''}`}
          />
        )}

        {/* Curseur */}
        {item.type === 'slider' && (
          <div className="vt-menu-gauge">
            <div className="vt-menu-gauge-track">
              <span
                style={{
                  width: `${((item.value as number) - (item.min || 0)) / ((item.max || 100) - (item.min || 0)) * 100}%`,
                }}
              />
            </div>
            <span className="vt-menu-gauge-value">{item.value}</span>
          </div>
        )}

        {/* Pourcentage */}
        {item.type === 'percentagepanel' && (
          <div className="vt-menu-gauge">
            <Icon name="chevron_left" className="vt-menu-chevron" />
            {item.minText && <span className="vt-menu-gauge-bound">{item.minText}</span>}
            <div className="vt-menu-gauge-track">
              <span style={{ width: `${Math.max(0, Math.min(100, (item.value as number) || 0))}%` }} />
            </div>
            {item.maxText && <span className="vt-menu-gauge-bound">{item.maxText}</span>}
            <span className="vt-menu-gauge-value">{Math.round((item.value as number) || 0)} %</span>
            <Icon name="chevron_right" className="vt-menu-chevron" />
          </div>
        )}
      </div>
    </div>
  )
}

export default MenuItemComponent
