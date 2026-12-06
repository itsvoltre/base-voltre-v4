import React from 'react';
import { Weight } from 'lucide-react';

/* Arc SVG ouvert en bas (270°), rayon 15 sur une boite 36×36. Tourne de 135°
   cote CSS pour demarrer en bas a gauche et finir en bas a droite. */
const GAUGE_R = 15;
const GAUGE_C = 2 * Math.PI * GAUGE_R;
const GAUGE_ARC = GAUGE_C * 0.75;

interface WeightGaugeProps {
  weight: number;
  maxWeight: number;
}

/** Jauge de charge partagee par l'inventaire joueur et les coffres. */
const WeightGauge: React.FC<WeightGaugeProps> = ({ weight, maxWeight }) => {
  const pct = maxWeight > 0 ? Math.min((weight / maxWeight) * 100, 100) : 0;
  const color = pct > 90 ? '#ef4444' : pct > 70 ? '#f59e0b' : 'var(--ni-accent, #646464)';

  return (
    <div className="ni-weight-gauge" title={`Charge : ${weight.toFixed(1)} / ${maxWeight.toFixed(1)} kg`}>
      <svg className="ni-weight-gauge-ring" viewBox="0 0 36 36">
        <circle
          className="ni-weight-gauge-track"
          cx="18" cy="18" r={GAUGE_R}
          style={{ strokeDasharray: `${GAUGE_ARC} ${GAUGE_C}` }}
        />
        <circle
          className="ni-weight-gauge-fill"
          cx="18" cy="18" r={GAUGE_R}
          style={{
            stroke: color,
            strokeDasharray: `${GAUGE_ARC} ${GAUGE_C}`,
            strokeDashoffset: GAUGE_ARC * (1 - pct / 100),
          }}
        />
      </svg>
      <Weight className="ni-weight-gauge-icon" size={15} />
    </div>
  );
};

export default React.memo(WeightGauge);
