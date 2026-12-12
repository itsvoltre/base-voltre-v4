import React, { useState, useEffect } from 'react';
import { VIPData, VIPAdvantageInfo } from '../types';
import { Icon } from '@/kit';

const GetParentResourceName = () => 'voltre-core';

interface BoutiqueVIPProps {
  primaryColor: string;
  userCoins: number;
  onPurchaseResult: (success: boolean, message: string, coins?: number) => void;
}

interface TierPurchaseInfo {
  price: number;
  blocked: boolean;
  blockedReason: string | null;
  upgradeDiscount: number;
}

const ICON_MAP: Record<string, React.ReactNode> = {
  zap: <Icon name="bolt" size={16} />,
  wrench: <Icon name="build" size={16} />,
  heart: <Icon name="favorite" size={16} />,
  package: <Icon name="package_2" size={16} />,
  trending: <Icon name="trending_up" size={16} />,
  sprout: <Icon name="psychiatry" size={16} />,
  wheat: <Icon name="grass" size={16} />,
  briefcase: <Icon name="work" size={16} />,
  move: <Icon name="open_with" size={16} />,
  user: <Icon name="person" size={16} />,
  shield: <Icon name="shield" size={16} />,
  sparkles: <Icon name="auto_awesome" size={16} />,
  crown: <Icon name="workspace_premium" size={16} />,
};

const TIERS = [
  { key: 'Basic', label: 'VIP Basic', color: '#f59e0b', icon: '⭐', price: 1000, durationDays: 31 },
  { key: 'Premium', label: 'VIP Premium', color: '#a855f7', icon: '💎', price: 2500, durationDays: 31 },
];

const BoutiqueVIP: React.FC<BoutiqueVIPProps> = ({ primaryColor, userCoins, onPurchaseResult }) => {
  const [vipData, setVipData] = useState<VIPData | null>(null);
  const [purchaseInfo, setPurchaseInfo] = useState<Record<string, TierPurchaseInfo>>({});
  const [loading, setLoading] = useState(true);
  const [buying, setBuying] = useState<string | null>(null);

  const fetchAllData = () => {
    Promise.all([
      fetch(`https://${GetParentResourceName()}/boutique:getVipData`, { method: 'POST' }).then(r => r.json()),
      fetch(`https://${GetParentResourceName()}/boutique:getVipPurchaseInfo`, { method: 'POST' }).then(r => r.json()),
    ])
      .then(([vip, info]) => {
        setVipData(vip);
        setPurchaseInfo(info || {});
        setLoading(false);
      })
      .catch(() => setLoading(false));
  };

  useEffect(() => {
    fetchAllData();
  }, []);

  const handleBuy = (tierKey: string) => {
    const info = purchaseInfo[tierKey];
    if (info?.blocked) return;

    const effectivePrice = info?.price ?? TIERS.find(t => t.key === tierKey)?.price ?? 0;
    if (userCoins < effectivePrice) {
      onPurchaseResult(false, 'Coins insuffisants');
      return;
    }
    setBuying(tierKey);
    fetch(`https://${GetParentResourceName()}/boutique:buyVip`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ tier: tierKey }),
    })
      .then(() => {
        setTimeout(() => {
          fetchAllData();
        }, 1500);
        setBuying(null);
      })
      .catch(() => setBuying(null));
  };

  const renderAdvantageValue = (val: boolean | string) => {
    if (val === true) return <Icon name="check" size={14} className="bvip-check" />;
    if (val === false) return <Icon name="close" size={14} className="bvip-cross" />;
    return <span className="bvip-val">{val}</span>;
  };

  const advantages: VIPAdvantageInfo[] = vipData?.advantages || [];

  return (
    <div className="bvip-page">
      {/* Header */}
      <div className="boutique-items-header">
        <div className="boutique-items-header-info">
          <h2>VIP</h2>
          <p>Débloquez des avantages exclusifs</p>
        </div>
      </div>

      {/* Current VIP Status */}
      {vipData?.isVip && vipData.type && (
        <div className="bvip-status">
          <div className="bvip-status-icon">
            <Icon name="workspace_premium" size={22} />
          </div>
          <div className="bvip-status-info">
            <span className="bvip-status-label">
              {TIERS.find(t => t.key === vipData.type)?.label || vipData.type}
            </span>
            {vipData.time && (
              <span className="bvip-status-time">
                <Icon name="schedule" size={12} />
                Expire dans {vipData.time.days}j {vipData.time.hours}h {vipData.time.minutes}min
              </span>
            )}
          </div>
          <div className="bvip-status-badge">
            Actif
          </div>
        </div>
      )}

      {/* Tier Cards */}
      <div className="bvip-tiers">
        {TIERS.map(tier => {
          const info = purchaseInfo[tier.key];
          const isActive = info?.blockedReason === 'already_active';
          const isDowngrade = info?.blockedReason === 'downgrade';
          const isBlocked = info?.blocked || false;
          const isUpgrade = !isBlocked && vipData?.isVip && (info?.upgradeDiscount ?? 0) > 0;
          const effectivePrice = info?.price ?? tier.price;
          const discount = info?.upgradeDiscount ?? 0;
          const canAfford = userCoins >= effectivePrice;

          return (
            <div
              key={tier.key}
              className={`bvip-tier-card ${isActive ? 'active' : ''} ${isDowngrade ? 'downgrade' : ''} ${tier.key === 'Premium' ? 'premium' : ''}`}

            >
              <div className="bvip-tier-header">
                <div className="bvip-tier-title">
                  <h3>{tier.label}</h3>
                  <span>{tier.durationDays} jours</span>
                </div>
                {tier.key === 'Premium' && <span className="bvip-tier-popular">Populaire</span>}
              </div>

              <div className="bvip-tier-price">
                {isUpgrade && discount > 0 ? (
                  <>
                    <span className="bvip-tier-price-original">{tier.price.toLocaleString()}</span>
                    <span className="bvip-tier-price-amount">{effectivePrice.toLocaleString()}</span>
                  </>
                ) : (
                  <span className="bvip-tier-price-amount">{effectivePrice.toLocaleString()}</span>
                )}
                <span className="bvip-tier-price-label">Coins</span>
              </div>

              {isUpgrade && discount > 0 && (
                <div className="bvip-upgrade-info">
                  <Icon name="arrow_upward" size={12} />
                  <span>-{discount.toLocaleString()} coins (VIP restant déduit)</span>
                </div>
              )}

              <div className="bvip-tier-features">
                {advantages.map((adv, i) => {
                  const val = tier.key === 'Basic' ? adv.basic : adv.premium;
                  const hasFeature = val !== false;
                  return (
                    <div key={i} className={`bvip-tier-feature ${!hasFeature ? 'disabled' : ''}`}>
                      <div className="bvip-tier-feature-check">
                        {hasFeature ? <Icon name="check" size={12} /> : <Icon name="close" size={12} />}
                      </div>
                      <span className="bvip-tier-feature-label">{adv.label}</span>
                      {typeof val === 'string' && <span className="bvip-tier-feature-val">{val}</span>}
                    </div>
                  );
                })}
              </div>

              <button
                className="bvip-tier-btn"
                style={{
                  opacity: (isDowngrade || (!canAfford && !isBlocked)) ? 0.5 : 1 }}
                disabled={isBlocked || buying !== null || !canAfford}
                onClick={() => handleBuy(tier.key)}
              >
                {buying === tier.key ? 'Achat en cours...'
                  : isActive ? 'Actif'
                  : isDowngrade ? <><Icon name="lock" size={12} /> VIP supérieur actif</>
                  : isUpgrade ? <><Icon name="arrow_upward" size={12} /> Passer au {tier.label}</>
                  : !canAfford ? 'Coins insuffisants'
                  : 'Acheter'}
                {!isBlocked && canAfford && buying !== tier.key && <Icon name="chevron_right" size={14} />}
              </button>
            </div>
          );
        })}
      </div>

      {/* Advantages Comparison Table */}
      <div className="bvip-comparison">
        <h3 className="bvip-comparison-title">
          <Icon name="star" size={16} />
          Comparaison détaillée
        </h3>
        <div className="bvip-table">
          <div className="bvip-table-header">
            <div className="bvip-table-cell bvip-table-label">Avantage</div>
            <div className="bvip-table-cell bvip-table-default">Sans VIP</div>
            <div className="bvip-table-cell">Basic</div>
            <div className="bvip-table-cell">Premium</div>
          </div>
          {advantages.map((adv, i) => (
            <div key={i} className="bvip-table-row">
              <div className="bvip-table-cell bvip-table-label">
                <span className="bvip-table-icon">
                  {ICON_MAP[adv.icon] || <Icon name="star" size={14} />}
                </span>
                <div>
                  <span className="bvip-table-name">{adv.label}</span>
                  <span className="bvip-table-desc">{adv.desc}</span>
                </div>
              </div>
              <div className="bvip-table-cell bvip-table-default">
                {adv.default ? <span className="bvip-val">{adv.default}</span> : <Icon name="close" size={14} className="bvip-cross" />}
              </div>
              <div className="bvip-table-cell">{renderAdvantageValue(adv.basic)}</div>
              <div className="bvip-table-cell">{renderAdvantageValue(adv.premium)}</div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
};

export default BoutiqueVIP;
