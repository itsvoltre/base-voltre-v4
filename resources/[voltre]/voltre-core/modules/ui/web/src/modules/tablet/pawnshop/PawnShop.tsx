import React, { useState, useEffect, useCallback, useRef, useMemo } from 'react';
import { generateAccentVars } from '@/utils/accentColors';
import { Icon, useScreenScale } from '@/kit';
import TabletShell from '@/kit/TabletShell';
import { PawnShopProps, PawnShopData, PawnShopListing, PawnShopInventoryItem, PawnShopPendingSale } from './types';
import './PawnShop.css';
import './PawnShopV3.gen.css';
import './PawnShopV3.css';
import { cacheImg } from '@shared/cacheVersion';

const GetParentResourceName = () => 'voltre-core';

const ItemImage: React.FC<{ name: string; label?: string; size?: number }> = ({ name, label, size }) => (
  <div className="pawnshop-item-image" style={size ? { width: size, height: size } : undefined}>
    <img
      src={cacheImg(`items/${name}.webp`)}
      alt={label || name}
      draggable={false}
      onLoad={(e) => {
        const fallback = (e.target as HTMLImageElement).nextElementSibling;
        if (fallback) (fallback as HTMLElement).style.display = 'none';
      }}
      onError={(e) => {
        const el = e.target as HTMLImageElement;
        if (!el.dataset.fallback) {
          el.dataset.fallback = '1';
          el.src = cacheImg('items/box.png');
        }
      }}
    />
    <div className="pawnshop-item-image-fallback"><Icon name="package_2" size={size ? Math.floor(size * 0.5) : 28} /></div>
  </div>
);

type TabType = 'browse' | 'sell' | 'mylistings' | 'revenue';

const PawnShop: React.FC<PawnShopProps> = ({ visible, onClose, primaryColor }) => {
  const [data, setData] = useState<PawnShopData | null>(null);
  const [activeTab, setActiveTab] = useState<TabType>('browse');
  const [hiding, setHiding] = useState(false);
  const [notification, setNotification] = useState<{ message: string; type: 'success' | 'error' } | null>(null);
  const [searchQuery, setSearchQuery] = useState('');
  const [buyQuantity, setBuyQuantity] = useState<Record<number, number>>({});
  const [sellItem, setSellItem] = useState<PawnShopInventoryItem | null>(null);
  const [sellPrice, setSellPrice] = useState('');
  const [sellCount, setSellCount] = useState('1');
  const [processing, setProcessing] = useState(false);
  const searchRef = useRef<HTMLInputElement>(null);
  const screenScale = useScreenScale();

  const accentColor = primaryColor || '#6CB8FF';
  const pawnshopAccentVars = useMemo(() => generateAccentVars('--pawnshop-accent', accentColor), [accentColor]);

  useEffect(() => {
    const handleMessage = (event: MessageEvent) => {
      const { action, data: d } = event.data;
      switch (action) {
        case 'pawnshop:open':
          if (d) { setData(d); setActiveTab('browse'); setSearchQuery(''); setSellItem(null); setSellPrice(''); setSellCount('1'); setBuyQuantity({}); setProcessing(false); }
          break;
        case 'pawnshop:close':
          setData(null);
          break;
        case 'pawnshop:update':
          if (d) setData(d);
          break;
        case 'pawnshop:buyResult':
          setProcessing(false);
          if (d?.success) { showNotification(d.message || 'Achat effectué !', 'success'); setBuyQuantity({}); }
          else { showNotification(d?.message || 'Erreur lors de l\'achat', 'error'); }
          break;
        case 'pawnshop:sellResult':
          setProcessing(false);
          if (d?.success) { showNotification(d.message || 'Annonce créée !', 'success'); setSellItem(null); setSellPrice(''); setSellCount('1'); }
          else { showNotification(d?.message || 'Erreur lors de la mise en vente', 'error'); }
          break;
        case 'pawnshop:cancelResult':
          setProcessing(false);
          if (d?.success) showNotification(d.message || 'Annonce supprimée', 'success');
          else showNotification(d?.message || 'Erreur', 'error');
          break;
        case 'pawnshop:collectResult':
          setProcessing(false);
          if (d?.success) showNotification(d.message || 'Gains encaissés !', 'success');
          else showNotification(d?.message || 'Erreur', 'error');
          break;
      }
    };
    window.addEventListener('message', handleMessage);
    return () => window.removeEventListener('message', handleMessage);
  }, []);

  const showNotification = useCallback((message: string, type: 'success' | 'error') => {
    setNotification({ message, type });
    setTimeout(() => setNotification(null), 3000);
  }, []);

  const handleClose = useCallback(() => {
    setHiding(true);
    setTimeout(() => {
      setHiding(false);
      onClose();
      fetch(`https://${GetParentResourceName()}/pawnshop:close`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({}) });
    }, 300);
  }, [onClose]);

  useEffect(() => {
    const handleKeyDown = (e: KeyboardEvent) => { if (e.key === 'Escape' && visible) handleClose(); };
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [visible, handleClose]);

  const handleBuy = async (listing: PawnShopListing, paymentType: 'cash' | 'bank') => {
    if (processing) return;
    const qty = buyQuantity[listing.id] || 1;
    setProcessing(true);
    try { await fetch(`https://${GetParentResourceName()}/pawnshop:buy`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ listingId: listing.id, quantity: qty, paymentType, isNpc: listing.isNpc }) }); } catch { setProcessing(false); }
  };

  const handleSell = async () => {
    if (processing || !sellItem) return;
    const price = parseInt(sellPrice);
    const count = parseInt(sellCount);
    if (!price || price <= 0 || !count || count <= 0) { showNotification('Prix ou quantité invalide', 'error'); return; }
    if (count > sellItem.count) { showNotification('Vous n\'en avez pas assez', 'error'); return; }
    setProcessing(true);
    try { await fetch(`https://${GetParentResourceName()}/pawnshop:sell`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ itemName: sellItem.name, itemLabel: sellItem.label, count, pricePerUnit: price }) }); } catch { setProcessing(false); }
  };

  const handleCancel = async (listingId: number) => {
    if (processing) return;
    setProcessing(true);
    try { await fetch(`https://${GetParentResourceName()}/pawnshop:cancel`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ listingId }) }); } catch { setProcessing(false); }
  };

  const handleCollectAll = async () => {
    if (processing || !data || data.pendingSales.length === 0) return;
    setProcessing(true);
    try { await fetch(`https://${GetParentResourceName()}/pawnshop:collectAll`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({}) }); } catch { setProcessing(false); }
  };

  const updateBuyQty = (listingId: number, delta: number, max: number) => {
    setBuyQuantity(prev => {
      const current = prev[listingId] || 1;
      const next = Math.max(1, Math.min(max, current + delta));
      return { ...prev, [listingId]: next };
    });
  };

  const filteredListings = data?.listings.filter(l => !searchQuery || l.itemLabel.toLowerCase().includes(searchQuery.toLowerCase())) || [];
  const npcListings = filteredListings.filter(l => l.isNpc);
  const playerListings = filteredListings.filter(l => !l.isNpc);
  const sellableItems = data?.playerInventory.filter(item => item.count > 0) || [];

  if (!visible || !data) return null;

  // Sections de la barre (libellés courts) et titre complet de chaque page
  const TABS: { key: TabType; label: string; title: string; icon: string }[] = [
    { key: 'browse', label: 'Marché', title: 'Marché aux puces', icon: 'storefront' },
    { key: 'sell', label: 'Vendre', title: 'Mettre en vente', icon: 'sell' },
    { key: 'mylistings', label: 'Annonces', title: 'Mes annonces', icon: 'format_list_numbered' },
    { key: 'revenue', label: 'Revenus', title: 'Revenus', icon: 'payments' },
  ];
  const tabTitle = TABS.find(t => t.key === activeTab)?.title || 'Marché aux puces';

  return (
    <>
      <TabletShell
        className="pawnshop-v3"
        apps={TABS.map(t => ({ id: t.key, label: t.label, icon: t.icon, count: t.key === 'mylistings' ? data.myListings.length : t.key === 'revenue' ? data.pendingSales.length : 0 }))}
        active={activeTab}
        onSelect={(id) => setActiveTab(id as TabType)}
        eyebrow={<>Marché aux puces · Taxe de vente {data.saleTax} %</>}
        title={tabTitle}
        headerRight={
          <div className="pawnshop-v3-money">
            <span><Icon name="payments" />${data.money.cash.toLocaleString()}</span>
            <span><Icon name="credit_card" />${data.money.bank.toLocaleString()}</span>
          </div>
        }
        hiding={hiding}
        accent={accentColor}
      >
        <div className="pawnshop-v3-legacy" style={{ zoom: screenScale, ...pawnshopAccentVars } as React.CSSProperties}>
        <div className="pawnshop-content">
          {activeTab === 'browse' && (
            <>
              <div className="pawnshop-content-header">
                <div className="pawnshop-content-header-info">
                  <h2>Parcourir le marché</h2>
                  <p>Articles de la boutique et annonces des joueurs</p>
                </div>
                <div className="pawnshop-search">
                  <Icon name="search" size={16} />
                  <input ref={searchRef} type="text" placeholder="Rechercher un article..." value={searchQuery} onChange={e => setSearchQuery(e.target.value)} />
                </div>
              </div>

              <div className="pawnshop-browse-content">
                {npcListings.length > 0 && (
                  <div className="pawnshop-section">
                    <h3 className="pawnshop-section-title"><Icon name="storefront" size={16} /> Boutique</h3>
                    <div className="pawnshop-items-grid">
                      {npcListings.map(listing => {
                        const qty = buyQuantity[listing.id] || 1;
                        const total = listing.pricePerUnit * qty;
                        return (
                          <div key={listing.id} className="pawnshop-item-card">
                            <ItemImage name={listing.itemName} label={listing.itemLabel} />
                            <div className="pawnshop-item-info">
                              <span className="pawnshop-item-label">{listing.itemLabel}</span>
                              <span className="pawnshop-item-price">${listing.pricePerUnit.toLocaleString()}</span>
                            </div>
                            <div className="pawnshop-item-bottom">
                              <div className="pawnshop-qty-control">
                                <button onClick={() => updateBuyQty(listing.id, -1, listing.count > 0 ? listing.count : 99)}><Icon name="remove" size={12} /></button>
                                <span>{qty}</span>
                                <button onClick={() => updateBuyQty(listing.id, 1, listing.count > 0 ? listing.count : 99)}><Icon name="add" size={12} /></button>
                              </div>
                              <div className="pawnshop-buy-buttons">
                                <button className="pawnshop-buy-btn" onClick={() => handleBuy(listing, 'cash')} disabled={processing || data.money.cash < total} title="Espèces"><Icon name="payments" size={13} /></button>
                                <button className="pawnshop-buy-btn" onClick={() => handleBuy(listing, 'bank')} disabled={processing || data.money.bank < total} title="Carte"><Icon name="credit_card" size={13} /></button>
                              </div>
                            </div>
                          </div>
                        );
                      })}
                    </div>
                  </div>
                )}

                {playerListings.length > 0 && (
                  <div className="pawnshop-section">
                    <h3 className="pawnshop-section-title"><Icon name="person" size={16} /> Annonces des joueurs</h3>
                    <div className="pawnshop-items-grid">
                      {playerListings.map(listing => {
                        const qty = buyQuantity[listing.id] || 1;
                        const total = listing.pricePerUnit * qty;
                        return (
                          <div key={listing.id} className="pawnshop-item-card player-listing">
                            <ItemImage name={listing.itemName} label={listing.itemLabel} />
                            <div className="pawnshop-item-info">
                              <span className="pawnshop-item-label">{listing.itemLabel}</span>
                              <span className="pawnshop-item-price">${listing.pricePerUnit.toLocaleString()}</span>
                              <span className="pawnshop-item-seller"><Icon name="person" size={10} /> {listing.sellerName} &middot; x{listing.count}</span>
                            </div>
                            <div className="pawnshop-item-bottom">
                              <div className="pawnshop-qty-control">
                                <button onClick={() => updateBuyQty(listing.id, -1, listing.count)}><Icon name="remove" size={12} /></button>
                                <span>{qty}</span>
                                <button onClick={() => updateBuyQty(listing.id, 1, listing.count)}><Icon name="add" size={12} /></button>
                              </div>
                              <div className="pawnshop-buy-buttons">
                                <button className="pawnshop-buy-btn" onClick={() => handleBuy(listing, 'cash')} disabled={processing || data.money.cash < total} title="Espèces"><Icon name="payments" size={13} /></button>
                                <button className="pawnshop-buy-btn" onClick={() => handleBuy(listing, 'bank')} disabled={processing || data.money.bank < total} title="Carte"><Icon name="credit_card" size={13} /></button>
                              </div>
                            </div>
                          </div>
                        );
                      })}
                    </div>
                  </div>
                )}

                {filteredListings.length === 0 && (
                  <div className="pawnshop-empty"><Icon name="search" size={48} /><p>Aucun article trouvé</p></div>
                )}
              </div>
            </>
          )}

          {activeTab === 'sell' && (
            <>
              <div className="pawnshop-content-header">
                <div className="pawnshop-content-header-info">
                  <h2>Mettre en vente</h2>
                  <p>Annonces : {data.myListings.length}/{data.maxListings}</p>
                </div>
              </div>

              <div className="pawnshop-sell-content">
                {!sellItem ? (
                  <>
                    <h3 className="pawnshop-section-title"><Icon name="package_2" size={16} /> Choisir un objet</h3>
                    {sellableItems.length > 0 ? (
                      <div className="pawnshop-inventory-grid">
                        {sellableItems.map(item => (
                          <button key={item.name} className="pawnshop-inv-item" onClick={() => { setSellItem(item); setSellCount('1'); setSellPrice(''); }}>
                            <ItemImage name={item.name} label={item.label} size={48} />
                            <span className="pawnshop-inv-item-label">{item.label}</span>
                            <span className="pawnshop-inv-item-count">x{item.count}</span>
                          </button>
                        ))}
                      </div>
                    ) : (
                      <div className="pawnshop-empty"><Icon name="package_2" size={48} /><p>Aucun objet à vendre</p></div>
                    )}
                  </>
                ) : (
                  <div className="pawnshop-sell-form">
                    <button className="pawnshop-back-btn" onClick={() => setSellItem(null)}><Icon name="chevron_right" size={14} style={{ transform: 'rotate(180deg)' }} /> Retour</button>

                    <div className="pawnshop-sell-item-preview">
                      <ItemImage name={sellItem.name} label={sellItem.label} size={52} />
                      <div>
                        <h3>{sellItem.label}</h3>
                        <p>Vous en possédez : x{sellItem.count}</p>
                      </div>
                    </div>

                    <div className="pawnshop-sell-fields">
                      <div className="pawnshop-field">
                        <label>Quantité à vendre</label>
                        <input type="number" min="1" max={sellItem.count} value={sellCount} onChange={e => setSellCount(e.target.value)} placeholder="1" />
                      </div>
                      <div className="pawnshop-field">
                        <label>Prix à l'unité ($)</label>
                        <input type="number" min="1" value={sellPrice} onChange={e => setSellPrice(e.target.value)} placeholder="100" />
                      </div>
                    </div>

                    {sellPrice && sellCount && parseInt(sellPrice) > 0 && parseInt(sellCount) > 0 && (
                      <div className="pawnshop-sell-summary">
                        <div className="pawnshop-sell-summary-row"><span>Total brut</span><span>${(parseInt(sellPrice) * parseInt(sellCount)).toLocaleString()}</span></div>
                        <div className="pawnshop-sell-summary-row tax"><span>Taxe ({data.saleTax} %)</span><span>-${Math.floor(parseInt(sellPrice) * parseInt(sellCount) * data.saleTax / 100).toLocaleString()}</span></div>
                        <div className="pawnshop-sell-summary-row total"><span>Vous recevrez</span><span>${Math.floor(parseInt(sellPrice) * parseInt(sellCount) * (100 - data.saleTax) / 100).toLocaleString()}</span></div>
                      </div>
                    )}

                    <button className="pawnshop-sell-submit" onClick={handleSell} disabled={processing || data.myListings.length >= data.maxListings}>
                      <Icon name="send" size={16} /> Mettre en vente
                    </button>
                    {data.myListings.length >= data.maxListings && (
                      <p className="pawnshop-sell-warning"><Icon name="error" size={14} /> Nombre maximum d'annonces atteint</p>
                    )}
                  </div>
                )}
              </div>
            </>
          )}

          {activeTab === 'mylistings' && (
            <>
              <div className="pawnshop-content-header">
                <div className="pawnshop-content-header-info">
                  <h2>Mes Annonces</h2>
                  <p>{data.myListings.length}/{data.maxListings} annonces actives</p>
                </div>
              </div>

              <div className="pawnshop-mylistings-content">
                {data.myListings.length > 0 ? (
                  <div className="pawnshop-listing-list">
                    {data.myListings.map(listing => (
                      <div key={listing.id} className="pawnshop-listing-row">
                        <ItemImage name={listing.itemName} label={listing.itemLabel} size={36} />
                        <div className="pawnshop-listing-info">
                          <span className="pawnshop-listing-label">{listing.itemLabel}</span>
                          <span className="pawnshop-listing-detail">x{listing.count} · ${listing.pricePerUnit.toLocaleString()} l'unité</span>
                        </div>
                        <span className="pawnshop-listing-total">${(listing.pricePerUnit * listing.count).toLocaleString()}</span>
                        <button className="pawnshop-listing-cancel" onClick={() => handleCancel(listing.id)} disabled={processing}><Icon name="delete" size={14} /> Annuler</button>
                      </div>
                    ))}
                  </div>
                ) : (
                  <div className="pawnshop-empty"><Icon name="format_list_numbered" size={48} /><p>Aucune annonce active</p></div>
                )}
              </div>
            </>
          )}

          {activeTab === 'revenue' && (
            <>
              <div className="pawnshop-content-header">
                <div className="pawnshop-content-header-info">
                  <h2>Revenus</h2>
                  <p>Récupérez l'argent de vos ventes</p>
                </div>
              </div>

              <div className="pawnshop-revenue-content">
                {data.pendingSales.length > 0 ? (
                  <>
                    <div className="pawnshop-revenue-total-card">
                      <Icon name="payments" size={24} />
                      <div>
                        <span className="pawnshop-revenue-total-label">Total à encaisser</span>
                        <span className="pawnshop-revenue-total-amount">${data.pendingSalesTotal.toLocaleString()}</span>
                      </div>
                      <button className="pawnshop-collect-all-btn" onClick={handleCollectAll} disabled={processing}>
                        <Icon name="payments" size={14} /> Tout encaisser
                      </button>
                    </div>
                    <div className="pawnshop-revenue-list">
                      {data.pendingSales.map(sale => (
                        <div key={sale.id} className="pawnshop-revenue-row">
                          <Icon name="payments" size={16} />
                          <span className="pawnshop-revenue-amount">${sale.amount.toLocaleString()}</span>
                        </div>
                      ))}
                    </div>
                  </>
                ) : (
                  <div className="pawnshop-empty"><Icon name="payments" size={48} /><p>Aucun revenu en attente</p></div>
                )}
              </div>
            </>
          )}
        </div>

        </div>
      </TabletShell>
      {notification && (
        <div className={`pawnshop-notification ${notification.type} vt-tablet-toast`}>
          {notification.type === 'success' ? <Icon name="check" size={16} /> : <Icon name="error" size={16} />}
          <span>{notification.message}</span>
        </div>
      )}
    </>
  );
};

export default PawnShop;
