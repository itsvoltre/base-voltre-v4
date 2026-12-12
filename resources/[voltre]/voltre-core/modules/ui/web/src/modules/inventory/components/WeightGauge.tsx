import React from 'react';

interface WeightGaugeProps {
  weight: number;
  maxWeight: number;
}

/** 12,4 et 30 : une décimale seulement quand elle compte. */
const formatKg = (v: number) =>
  (Math.round(v * 10) / 10).toLocaleString('fr-FR', { maximumFractionDigits: 1 });

/** Charge portée : valeur et barre, partagées par l'inventaire joueur et les coffres.
 *  La barre passe au rouge au-delà de 90 % : c'est la seule vraie alerte. */
const WeightGauge: React.FC<WeightGaugeProps> = ({ weight, maxWeight }) => {
  const pct = maxWeight > 0 ? Math.min((weight / maxWeight) * 100, 100) : 0;

  return (
    <div className="ni-weight" title={`Charge : ${formatKg(weight)} / ${formatKg(maxWeight)} kg`}>
      <div className="ni-weight-value">
        <b>{formatKg(weight)}</b>
        <span> / {formatKg(maxWeight)} kg</span>
      </div>
      <div className={`vt-bar ni-weight-bar ${pct > 90 ? 'ni-weight-full' : ''}`}>
        <span style={{ width: `${pct}%` }} />
      </div>
    </div>
  );
};

export default React.memo(WeightGauge);
