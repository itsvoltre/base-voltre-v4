import React, { useState, useEffect, useCallback, useRef, useMemo } from 'react';
import { generateAccentVars } from '@/utils/accentColors';
import { BoutiqueProps, BoutiqueItem, DailyShopItem, UserInfo, BoutiquePage, PlayerWeaponSummary, NightMarketCard } from './types';
import { Icon, useScreenScale } from '@/kit';
import TabletShell from '@/kit/TabletShell';
import BoutiqueHome from './pages/BoutiqueHome';
import BoutiqueDailyShop from './pages/BoutiqueDailyShop';
import BoutiqueItems from './pages/BoutiqueItems';
import BoutiqueCrates from './pages/BoutiqueCrates';
import BoutiqueDetail from './components/BoutiqueDetail';
import BoutiqueNightMarket from './pages/BoutiqueNightMarket';
import BoutiqueVIP from './pages/BoutiqueVIP';
import BoutiqueBattlePass from './pages/BoutiqueBattlePass';
import './Boutique.css';
import './BoutiqueV3.gen.css';
import './BoutiqueV3.css';

const GetParentResourceName = () => 'voltre-core';

const PAGE_TITLES: Record<BoutiquePage, string> = {
  home: 'Accueil',
  daily: 'Boutique du jour',
  vehicles: 'Véhicules',
  weapons: 'Armes',
  packs: 'Packs',
  boosts: 'Boosts',
  crates: 'Caisses',
  customization: "Personnalisation d'armes",
  nightmarket: 'Night Market',
  history: 'Historique',
  vip: 'VIP',
  battlepass: 'Passe de Combat',
};

// Sections de la barre du cadre : celles qu'on atteint depuis l'accueil (libellé de 10 caractères au plus)
const SECTIONS: { id: BoutiquePage; court: string; icon: string }[] = [
  { id: 'home', court: 'Accueil', icon: 'storefront' },
  { id: 'daily', court: 'Du jour', icon: 'today' },
  { id: 'nightmarket', court: 'Nocturne', icon: 'local_fire_department' },
  { id: 'vehicles', court: 'Véhicules', icon: 'directions_car' },
  { id: 'weapons', court: 'Armes', icon: 'swords' },
  { id: 'customization', court: 'Custom', icon: 'tune' },
  { id: 'packs', court: 'Packs', icon: 'package_2' },
  { id: 'vip', court: 'VIP', icon: 'workspace_premium' },
  { id: 'battlepass', court: 'Passe', icon: 'military_tech' },
];

const Boutique: React.FC<BoutiqueProps> = ({ visible, onClose, primaryColor, serverConfig }) => {
  const overlayRef = useRef<HTMLDivElement | null>(null);
  const screenScale = useScreenScale();
  const [serverBackground, setServerBackground] = useState<string>(serverConfig.serverBackground || '');

  useEffect(() => {
    if (serverConfig.serverBackground) setServerBackground(serverConfig.serverBackground);
  }, [serverConfig.serverBackground]);

  useEffect(() => {
    if (!overlayRef.current) return;
    if (serverBackground) {
      overlayRef.current.style.setProperty('--bq-server-bg', `url("${serverBackground}")`);
    } else {
      overlayRef.current.style.removeProperty('--bq-server-bg');
    }
  }, [serverBackground, visible]);

  const boutiqueAccentVars = useMemo(
    () => generateAccentVars('--boutique-accent', primaryColor),
    [primaryColor]
  );
  const [currentPage, setCurrentPage] = useState<BoutiquePage>('home');
  const [items, setItems] = useState<Record<string, BoutiqueItem[]>>({});
  const [dailyItems, setDailyItems] = useState<DailyShopItem[]>([]);
  const [userInfo, setUserInfo] = useState<UserInfo>({ coins: 0 });
  const [selectedItem, setSelectedItem] = useState<BoutiqueItem | DailyShopItem | null>(null);
  const [detailOpen, setDetailOpen] = useState(false);
  const [notification, setNotification] = useState<{ message: string; type: 'success' | 'error' } | null>(null);
  const [hiding, setHiding] = useState(false);
  const [boutiqueLink, setBoutiqueLink] = useState('');
  const [previewMode, setPreviewMode] = useState(false);
  const [pageTransition, setPageTransition] = useState(false);
  const pageTransitionRef = useRef<ReturnType<typeof setTimeout> | null>(null);
  const [playerWeapons, setPlayerWeapons] = useState<PlayerWeaponSummary[]>([]);
  const [nightMarketActive, setNightMarketActive] = useState(false);
  const [nightMarketCards, setNightMarketCards] = useState<NightMarketCard[]>([]);
  const [nightMarketTimeLeft, setNightMarketTimeLeft] = useState(0);

  useEffect(() => {
    const handleMessage = (event: MessageEvent) => {
      const data = event.data;
      switch (data.action) {
        case 'boutique:open':
          if (data.userInfo) setUserInfo(data.userInfo);
          if (data.items) setItems(data.items);
          if (data.dailyItems) setDailyItems(data.dailyItems);
          if (data.boutiqueLink) setBoutiqueLink(data.boutiqueLink);
          if (data.serverBackground) setServerBackground(data.serverBackground);
          if (data.nightMarket) {
            setNightMarketActive(data.nightMarket.active || false);
            setNightMarketCards((data.nightMarket.cards || []).map((c: any) => ({ ...c, revealed: false })));
            setNightMarketTimeLeft(data.nightMarket.timeLeft || 0);
          }
          setCurrentPage('home');
          break;
        case 'boutique:updateCoins':
          setUserInfo(prev => ({ ...prev, coins: data.coins }));
          break;
        case 'boutique:items':
          setItems(prev => ({ ...prev, [data.category]: data.items }));
          break;
        case 'boutique:dailyItems':
          setDailyItems(data.items || []);
          break;
        case 'boutique:purchaseResult':
          if (data.success) {
            showNotification(data.message || 'Achat effectué !', 'success');
            if (data.coins !== undefined) setUserInfo(prev => ({ ...prev, coins: data.coins }));
          } else {
            showNotification(data.message || "Erreur lors de l'achat", 'error');
          }
          break;
        case 'boutique:crateResult':
          if (data.reward) {
            showNotification(`Tu as obtenu : ${data.reward.label} !`, 'success');
            if (data.coins !== undefined) setUserInfo(prev => ({ ...prev, coins: data.coins }));
          }
          break;
        case 'boutique:startPreview':
          setPreviewMode(true);
          break;
        case 'boutique:stopPreview':
          setPreviewMode(false);
          break;
        case 'boutique:previewDenied':
          showNotification('Tu dois être en safezone pour prévisualiser un véhicule.', 'error');
          break;
        case 'boutique:weaponsList':
          if (data.weapons) {
            setPlayerWeapons(data.weapons.map((w: any) => ({
              name: w.name,
              label: w.label,
              componentCount: (w.components || []).filter((c: any) => c.hash).length,
              installedCount: (w.components || []).filter((c: any) => c.hash && c.installed).length,
            })));
          }
          break;
        case 'boutique:nightmarket:started':
          setNightMarketActive(true);
          break;
        case 'boutique:nightmarket:stopped':
          setNightMarketActive(false);
          setNightMarketCards([]);
          if (currentPage === 'nightmarket') setCurrentPage('home');
          break;
      }
    };
    window.addEventListener('message', handleMessage);
    return () => window.removeEventListener('message', handleMessage);
  }, []);

  useEffect(() => {
    if (!visible) return;
    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        if (previewMode) handleStopPreview();
        else if (detailOpen) { setDetailOpen(false); setSelectedItem(null); }
        else if (currentPage !== 'home') handlePageChange('home');
        else handleClose();
      }
    };
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [visible, detailOpen, previewMode, currentPage]);

  const showNotification = (message: string, type: 'success' | 'error') => {
    // setNotification({ message, type });
    // setTimeout(() => setNotification(null), 3000);
  };

  const handleClose = useCallback(() => {
    setHiding(true);
    fetch(`https://${GetParentResourceName()}/boutique:close`, { method: 'POST' });
    setTimeout(() => { setHiding(false); onClose(); }, 300);
  }, [onClose]);

  const handlePurchase = useCallback((item: BoutiqueItem | DailyShopItem, quantity?: number) => {
    fetch(`https://${GetParentResourceName()}/boutique:purchase`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        id: item.id,
        category: 'category' in item ? item.category : item.type,
        quantity: quantity || 1,
        price: item.price,
      }),
    });
  }, []);

  const handleOpenCrate = useCallback((crateId: string, quantity: number) => {
    fetch(`https://${GetParentResourceName()}/boutique:openCrate`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ crateId, quantity }),
    });
  }, []);

  const handleOpenTebex = useCallback(() => {
    if (!boutiqueLink) return;
    const url = 'https://' + boutiqueLink;
    fetch(`https://${GetParentResourceName()}/boutique:openTebex`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ url }),
    });
  }, [boutiqueLink]);

  const handlePreviewVehicle = useCallback((model: string, item?: BoutiqueItem | DailyShopItem) => {
    const itemData = item ? {
      id: item.id,
      category: 'category' in item ? item.category : item.type,
      price: item.price,
    } : undefined;
    fetch(`https://${GetParentResourceName()}/boutique:previewVehicle`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ model, itemData }),
    });
  }, []);

  const handleRotatePreview = useCallback((direction: 'left' | 'right') => {
    fetch(`https://${GetParentResourceName()}/boutique:rotate`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ direction }),
    });
  }, []);

  const handleStopPreview = useCallback(() => {
    fetch(`https://${GetParentResourceName()}/boutique:stopPreview`, { method: 'POST' });
    setPreviewMode(false);
  }, []);

  const handleBuyFromPreview = useCallback(() => {
    fetch(`https://${GetParentResourceName()}/boutique:buyFromPreview`, { method: 'POST' });
    setPreviewMode(false);
  }, []);

  const handleItemClick = (item: BoutiqueItem | DailyShopItem) => {
    setSelectedItem(item);
    setDetailOpen(true);
  };

  const handlePageChange = (page: BoutiquePage) => {
    if (page === currentPage) return;
    setDetailOpen(false);
    setSelectedItem(null);

    if (page === 'customization') {
      fetch(`https://${GetParentResourceName()}/boutique:getWeapons`, { method: 'POST' });
    }

    if (pageTransitionRef.current) {
      clearTimeout(pageTransitionRef.current);
      pageTransitionRef.current = null;
    }

    setPageTransition(true);
    pageTransitionRef.current = setTimeout(() => {
      pageTransitionRef.current = null;
      setCurrentPage(page);
      requestAnimationFrame(() => {
        requestAnimationFrame(() => setPageTransition(false));
      });
    }, 120);
  };

  if (!visible) return null;

  const renderContent = () => {
    switch (currentPage) {
      case 'home':
        return (
          <BoutiqueHome
            primaryColor={primaryColor}
            serverConfig={serverConfig}
            dailyItems={dailyItems}
            nightMarketActive={nightMarketActive}
            nightMarketTimeLeft={nightMarketTimeLeft}
            onNavigate={handlePageChange}
            onItemClick={handleItemClick}
          />
        );
      case 'daily':
        return (
          <BoutiqueDailyShop
            primaryColor={primaryColor}
            items={dailyItems}
            onItemClick={handleItemClick}
            userCoins={userInfo.coins}
          />
        );
      case 'vehicles':
      case 'weapons':
      case 'packs':
      case 'boosts':
        return (
          <BoutiqueItems
            primaryColor={primaryColor}
            items={items[currentPage] || []}
            category={currentPage}
            loading={false}
            onItemClick={handleItemClick}
            onPreview={currentPage === 'vehicles' ? handlePreviewVehicle : undefined}
          />
        );
      case 'crates':
        return (
          <BoutiqueCrates
            primaryColor={primaryColor}
            items={items.crates || []}
            loading={false}
            onItemClick={handleItemClick}
            onOpenCrate={handleOpenCrate}
            userCoins={userInfo.coins}
          />
        );
      case 'nightmarket':
        return nightMarketActive ? (
          <BoutiqueNightMarket
            primaryColor={primaryColor}
            cards={nightMarketCards}
            userCoins={userInfo.coins}
            timeLeft={nightMarketTimeLeft}
            onPurchaseResult={(success, message, coins) => {
              showNotification(message, success ? 'success' : 'error');
              if (success && coins !== undefined) setUserInfo(prev => ({ ...prev, coins }));
            }}
          />
        ) : (
          <div className="boutique-nm-inactive">
            <Icon name="local_fire_department" size={48} className="boutique-nm-inactive-icon" />
            <p>Aucun Night Market en cours</p>
            <span>Reviens plus tard, un événement sera peut-être lancé !</span>
          </div>
        );
      case 'customization':
        return (
          <div className="boutique-wcustom-page">
            <div className="boutique-items-header">
              <div className="boutique-items-header-info">
                <h2>Personnalisation d'armes</h2>
                <p>Sélectionne une arme pour la personnaliser</p>
              </div>
              <span className="boutique-items-count">
                {playerWeapons.length} arme{playerWeapons.length > 1 ? 's' : ''}
              </span>
            </div>
            {playerWeapons.length > 0 ? (
              <div className="boutique-wcustom-grid">
                {playerWeapons.map((weapon, i) => {
                  const hasCustom = weapon.componentCount > 0;
                  return (
                    <div
                      key={i}
                      className={`boutique-wcustom-card ${!hasCustom ? 'no-custom' : ''}`}
                      onClick={() => {
                        if (!hasCustom) return;
                        fetch(`https://${GetParentResourceName()}/boutique:openWeaponCustom`, {
                          method: 'POST',
                          headers: { 'Content-Type': 'application/json' },
                          body: JSON.stringify({ weaponName: weapon.name }),
                        });
                      }}
                    >
                      <div className="boutique-wcustom-card-icon"><Icon name="swords" size={28} /></div>
                      <div className="boutique-wcustom-card-info">
                        <span className="boutique-wcustom-card-name">{weapon.label}</span>
                        {hasCustom ? (
                          <span className="boutique-wcustom-card-count">
                            {weapon.installedCount}/{weapon.componentCount} installés
                          </span>
                        ) : (
                          <span className="boutique-wcustom-card-count">Aucune personnalisation</span>
                        )}
                      </div>
                      {hasCustom && weapon.installedCount === weapon.componentCount && (
                        <div className="boutique-wcustom-card-complete"><Icon name="check" size={16} /></div>
                      )}
                    </div>
                  );
                })}
              </div>
            ) : (
              <div className="boutique-empty">
                <Icon name="swords" size={48} className="boutique-empty-icon" />
                <p>Tu ne possèdes aucune arme</p>
              </div>
            )}
          </div>
        );
      case 'vip':
        return (
          <BoutiqueVIP
            primaryColor={primaryColor}
            userCoins={userInfo.coins}
            onPurchaseResult={(success, message, coins) => {
              showNotification(message, success ? 'success' : 'error');
              if (success && coins !== undefined) setUserInfo(prev => ({ ...prev, coins }));
            }}
          />
        );
      case 'battlepass':
        return (
          <BoutiqueBattlePass
            primaryColor={primaryColor}
            onNotification={showNotification}
            onCoinsUpdate={(coins) => setUserInfo(prev => ({ ...prev, coins }))}
          />
        );
      default:
        return null;
    }
  };

  const fidelity = userInfo.fidelity || 0;
  const fidelityPct = Math.min((fidelity / 5000) * 100, 100);
  const isHome = currentPage === 'home';

  // Le Night Market n'apparaît dans la barre que pendant l'évènement
  const sections = SECTIONS.filter(sec => sec.id !== 'nightmarket' || nightMarketActive);
  const serverName = serverConfig.serverName || 'Voltre';

  return (
    <>
      <TabletShell
        className={`boutique-v3 ${previewMode ? 'boutique-preview-active' : ''}`}
        apps={sections.map(sec => ({ id: sec.id, label: sec.court, icon: sec.icon }))}
        active={currentPage}
        onSelect={(id) => handlePageChange(id as BoutiquePage)}
        logo={serverConfig.serverIcon || undefined}
        eyebrow={isHome ? 'Boutique officielle' : <>{serverName} · Boutique</>}
        title={isHome ? serverName : PAGE_TITLES[currentPage]}
        headerRight={
          <div className="bq-v3-wallet">
            <div className="bq-fidelity-inline" title={`${fidelity.toLocaleString()} / 5 000 points`}>
              <span className="bq-fidelity-label">Fidélité</span>
              <div className="bq-fidelity-bar"><div className="bq-fidelity-fill" style={{ width: `${fidelityPct}%` }} /></div>
              <span className="bq-fidelity-value">{fidelity.toLocaleString()}</span>
              <span className="bq-fidelity-max">/ 5 000</span>
            </div>

            <div className="bq-coins-inline">
              <span className="bq-coins-value">{userInfo.coins.toLocaleString()}</span>
              <span className="bq-coins-label">Coins</span>
            </div>

            {boutiqueLink && (
              <button className="bq-tebex-btn" onClick={handleOpenTebex}>
                <Icon name="add_card" />
                <span>Recharger</span>
              </button>
            )}
          </div>
        }
        hiding={hiding}
        accent={primaryColor}
      >
        <div
          ref={overlayRef}
          className="boutique-v3-legacy"
          style={{ zoom: screenScale, ...boutiqueAccentVars } as React.CSSProperties}
        >
          {/* Content */}
          <div className={`bq-content ${pageTransition ? 'bq-content-transitioning' : 'bq-content-visible'}`}>
            {renderContent()}
          </div>

          {detailOpen && selectedItem && (
            <BoutiqueDetail
              item={selectedItem}
              primaryColor={primaryColor}
              userCoins={userInfo.coins}
              onClose={() => { setDetailOpen(false); setSelectedItem(null); }}
              onPurchase={handlePurchase}
              onPreview={handlePreviewVehicle}
            />
          )}
        </div>
      </TabletShell>

      {notification && (
        <div className={`boutique-notification boutique-notification-${notification.type} vt-tablet-toast`}>
          {notification.message}
        </div>
      )}
    </>
  );
};

export default Boutique;
