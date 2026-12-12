import React, { useState, useEffect } from 'react';
import { hudPositionManager } from '../../utils/hudPositionManager';
import { getAnchorTransform } from '../../utils/anchorPositioning';
import CircularProgressBar from './CircularProgressBar';
import { Icon } from '@/kit';
import './SpeedometerV3.css';

interface SpeedometerProps {
  serverConfig: {
    serverName: string;
    serverColor: string;
    serverIcon: string;
    serverDiscord: string;
  };
  previewMode?: boolean;
  previewPosition?: { x: number; y: number };
  hudEditorOpen?: boolean;
  speedometerColors?: any;
  globalConfig?: {
    primaryColor: string;
    theme: 'dark' | 'light';
    style: 'modern' | 'compact';
  };
}

interface VehicleData {
  speed: number;
  rpm: number;
  gear: number;
  fuel: number;
  damage: number;
  engine: boolean;
  door: boolean;
  light: boolean;
  belt: boolean;
  handbrake: boolean;
}

const Speedometer: React.FC<SpeedometerProps> = ({ serverConfig, previewMode = false, previewPosition, hudEditorOpen = false, speedometerColors, globalConfig }) => {
  const [visible, setVisible] = useState(false);
  const [actualPosition, setActualPosition] = useState<{ x: number; y: number; anchor: string } | null>(null);

  const primaryColor = globalConfig?.primaryColor || serverConfig.serverColor;
  const colors = {
    speed: speedometerColors?.speed || primaryColor,
    fuel: speedometerColors?.fuel || primaryColor,
  };
  const [vehicleData, setVehicleData] = useState<VehicleData>({
    speed: 0,
    rpm: 0,
    gear: 1,
    fuel: 100,
    damage: 100,
    engine: false,
    door: false,
    light: false,
    belt: false,
    handbrake: false,
  });

  useEffect(() => {
    if (previewMode) {
      setVisible(true);
      setVehicleData({
        speed: 178,
        rpm: 0.65,
        gear: 3,
        fuel: 61,
        damage: 90,
        engine: true,
        door: false,
        light: true,
        belt: true,
        handbrake: false,
      });
      return;
    }

    hudPositionManager.onReady(() => {
      const savedPos = hudPositionManager.getPosition('speedometer');
      if (savedPos) {
        setActualPosition(savedPos);
      }
    });

    const handleMessage = (event: MessageEvent) => {
      const data = event.data;

      switch (data.type || data.action) {
        case 'inCar':
          setVisible(true);
          break;

        case 'outCar':
          setVisible(false);
          break;

        case 'carStatus':
          setVehicleData({
            speed: data.speed || 0,
            rpm: data.rpm || 0,
            gear: data.gear || 1,
            fuel: data.fuel || 100,
            damage: Math.floor((data.ehealt || 1000) / 10),
            engine: data.engine || false,
            door: data.door || false,
            light: data.light || false,
            belt: data.belt || false,
            handbrake: data.hbreake || false,
          });
          break;
      }
    };

    window.addEventListener('message', handleMessage);
    return () => window.removeEventListener('message', handleMessage);
  }, [previewMode]);

  // No more complex calculations needed!

  // DA Voltre : blanc, et le rouge d'alerte seulement quand le moteur est très abîmé
  const gearColor = vehicleData.damage > 30 ? 'var(--vt-text)' : 'var(--vt-danger)';
  const damageColor = vehicleData.damage > 30 ? 'var(--vt-text)' : 'var(--vt-danger)';
  // Voyants : allumés en blanc, éteints en blanc 35 %
  const lit = (on: boolean) => (on ? 'var(--vt-text)' : 'var(--vt-text-4)');

  const positionStyle = previewMode && previewPosition
    ? {
        left: `0px`,
        top: `0px`,
        transform: 'none',
      }
    : actualPosition
    ? {
        left: `${actualPosition.x}%`,
        top: `${actualPosition.y}%`,
        transform: getAnchorTransform(actualPosition.anchor as any),
      }
    : {};

  if ((!visible && !previewMode) || (hudEditorOpen && !previewMode)) return null;

  return (
    <div
      className={previewMode ? "relative spd-v3" : "fixed pointer-events-none spd-v3"}
      style={{
        ...positionStyle,
        zIndex: 100,
        width: '32vh',
        height: '22vh',
      }}
      data-theme={globalConfig?.theme}
      data-style={globalConfig?.style}
    >
      <div className="relative flex items-center justify-center" style={{ width: '100%', height: '100%' }}>
        {/* Speed bar: 260° arc from bottom-left */}
        <CircularProgressBar
          value={vehicleData.speed}
          max={240}
          radius={120}
          strokeWidth={6}
          color={colors.speed}
          startAngle={125.5}
          endAngle={125.5 + 180}
          clockwise={false}
          viewBoxSize={270}
          centerX={135}
          centerY={135}
          className="absolute"
          style={{ width: '100%', height: '100%' }}
        />

        {/* RPM bar: 60° arc on top (symmetric around -90°) */}
        <CircularProgressBar
          value={vehicleData.rpm * 10000}
          max={8000}
          radius={100}
          strokeWidth={6}
          color={colors.speed}
          startAngle={-120}
          endAngle={-60}
          clockwise={false}
          viewBoxSize={270}
          centerX={135}
          centerY={135}
          className="absolute"
          style={{ width: '100%', height: '100%' }}
        />

        {/* Gear */}
        <div
          className="absolute flex items-center justify-center"
          style={{
            top: '3.75vh',
            width: '5vh',
            height: '2vh',
          }}
        >
          <span
            className="spd-gear"
            style={{
              fontSize: '2vh',
              color: gearColor,
            }}
          >
            {vehicleData.gear}
          </span>
        </div>

        {/* Speed */}
        <div
          className="absolute flex flex-col items-center justify-center"
          style={{
            top: '8vh',
            width: '10vh',
            height: '5vh',
          }}
        >
          <span
            className="spd-speed"
            style={{
              fontSize: '4.75vh',
            }}
          >
            {vehicleData.speed}
          </span>
          <span
            className="spd-unit uppercase"
            style={{
              fontSize: '1.25vh',
            }}
          >
            km/h
          </span>
        </div>

        {/* Voyants, rangée 1 : ceinture, frein à main */}
        <div
          className="absolute flex items-center justify-center gap-[1vh]"
          style={{
            bottom: '4.75vh',
            width: '10vh',
            height: '1.9vh',
          }}
        >
          <Icon
            name="airline_seat_recline_normal"
            className="spd-light"
            style={{
              fontSize: "1.9vh",
              color: lit(vehicleData.belt),
            }}
          />

          <Icon
            name="local_parking"
            className="spd-light"
            style={{
              fontSize: '1.9vh',
              color: lit(vehicleData.handbrake),
            }}
          />
        </div>

        {/* Vehicle indicators row 2 */}
        <div
          className="absolute flex items-center justify-center gap-[1vh]"
          style={{
            bottom: '2.25vh',
            width: '12vh',
            height: '2vh',
          }}
        >
          <Icon
            name="car_repair"
            className="spd-light"
            style={{
              fontSize: "1.9vh",
              color: lit(vehicleData.engine),
            }}
          />

          <Icon
            name="door_open"
            className="spd-light"
            style={{
              fontSize: "1.9vh",
              color: lit(vehicleData.door),
            }}
          />

          <Icon
            name="flashlight_on"
            className="spd-light"
            style={{
              fontSize: "1.9vh",
              color: lit(vehicleData.light),
            }}
          />
        </div>

        {/* Fuel indicator with circular progress */}
        <div
          className="absolute flex items-center justify-center"
          style={{
            right: '4vh',
            top: '11.5vh',
            width: '4vh',
            height: '4vh',
          }}
        >
          <CircularProgressBar
            value={vehicleData.fuel}
            max={100}
            radius={18}
            strokeWidth={4}
            color={colors.fuel}
            startAngle={90}
            clockwise={false}
            className="absolute"
            style={{ width: '100%', height: '100%' }}
          />
          <Icon
            name="local_gas_station"
            className="spd-light"
            style={{
              fontSize: '1.7vh',
              color: vehicleData.fuel > 20 ? 'var(--vt-text)' : 'var(--vt-danger)',
              zIndex: 1,
            }}
          />
        </div>

        {/* Damage indicator with circular progress */}
        <div
          className="absolute flex items-center justify-center"
          style={{
            top: '15vh',
            right: '7vh',
            width: '4vh',
            height: '4vh',
          }}
        >
          <CircularProgressBar
            value={vehicleData.damage}
            max={100}
            radius={18}
            strokeWidth={4}
            color={damageColor}
            startAngle={90}
            clockwise={false}
            className="absolute"
            style={{ width: '100%', height: '100%' }}
          />
          <Icon
            name="build"
            className="spd-light"
            style={{
              fontSize: '1.6vh',
              color: damageColor,
              zIndex: 1,
            }}
          />
        </div>
      </div>
    </div>
  );
};

export default Speedometer;
