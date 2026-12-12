/**
 * Codes couleur GTA (~r~, ~g~, ~b~…) rendus selon la DA Voltre :
 * - le rouge (~r~) reste une alerte : rouge discret (var(--vt-danger)) ;
 * - le gris (~c~, ~m~) estompe le texte ;
 * - toute autre couleur (vert, bleu, jaune, couleur du serveur…) ne colore plus :
 *   le passage est seulement mis en gras, pour garder l'insistance voulue ;
 * - ~h~ met en gras, ~s~ / ~n~ reviennent au texte normal.
 * Les classes (vt-gta-*) sont stylées dans MenuV3.css ; sur une ligne choisie
 * (fond accent), tout reprend la couleur du texte de la ligne.
 */
import React from 'react'

const STRONG = new Set(['~g~', '~b~', '~y~', '~p~', '~o~', '~w~', '~u~', '~l~'])
const DIM = new Set(['~c~', '~m~'])
const RESET = new Set(['~s~', '~n~'])

export function gtaText(text: unknown): JSX.Element[] {
  if (!text || typeof text !== 'string') {
    return [<span key="0">{String(text || '')}</span>]
  }
  const parts = text.split(/(~[a-z]~)/gi)
  const elements: JSX.Element[] = []
  let cls = ''
  let bold = false
  parts.forEach((part, index) => {
    const code = part.toLowerCase()
    if (/^~[a-z]~$/.test(code)) {
      if (code === '~r~') cls = 'vt-gta-danger'
      else if (DIM.has(code)) cls = 'vt-gta-dim'
      else if (STRONG.has(code)) cls = 'vt-gta-strong'
      else if (code === '~h~') bold = true
      else if (RESET.has(code)) { cls = ''; bold = false }
      return
    }
    if (!part) return
    const className = [cls, bold ? 'vt-gta-strong' : ''].filter(Boolean).join(' ')
    elements.push(<span key={index} className={className || undefined}>{part}</span>)
  })
  return elements
}
