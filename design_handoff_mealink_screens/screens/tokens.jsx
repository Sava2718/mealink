// MEALINK design tokens — mirrors DesignSystem.swift
const ML = {
  // Primary
  primary: '#FF6B35',
  primaryLight: '#FFE8DE',
  primaryDark: '#E55A2B',
  // Secondary
  secondary: '#2D3A3A',
  // Accent
  accent: '#4ECDC4',
  // Status
  success: '#7CB342',
  warning: '#FFB300',
  danger: '#EF5350',
  // Neutral
  bg: '#FAFAF8',
  card: '#FFFFFF',
  text: '#2D3A3A',
  textLight: '#6B7280',
  border: '#E8E8E8',
  // Status surfaces
  successBg: '#E8F5E9',
  warnBg: '#FFE0B2',
  dangerBg: '#FFEBEE',
  // Bg variants used by HealthLog
  bgMint: '#F0F7F7',
};

const ML_FONT = '"Hiragino Sans", "Hiragino Kaku Gothic ProN", -apple-system, BlinkMacSystemFont, "Helvetica Neue", Arial, sans-serif';

// ────────────────────────────────────────────────────────────
// Status bar (iOS) — light bg
function PhoneBar({ dark = false, time = '9:41' }) {
  const c = dark ? '#fff' : '#000';
  return (
    <div style={{
      display: 'flex', alignItems: 'center', justifyContent: 'space-between',
      padding: '14px 28px 8px', fontFamily: ML_FONT,
    }}>
      <span style={{ fontWeight: 600, fontSize: 15, color: c }}>{time}</span>
      <div style={{ display: 'flex', gap: 6, alignItems: 'center' }}>
        <svg width="17" height="10" viewBox="0 0 17 10"><g fill={c}>
          <rect x="0" y="6" width="3" height="4" rx="0.6"/>
          <rect x="4.5" y="4" width="3" height="6" rx="0.6"/>
          <rect x="9" y="2" width="3" height="8" rx="0.6"/>
          <rect x="13.5" y="0" width="3" height="10" rx="0.6"/>
        </g></svg>
        <svg width="24" height="11" viewBox="0 0 24 11"><rect x="0.5" y="0.5" width="20" height="10" rx="3" stroke={c} strokeOpacity="0.4" fill="none"/><rect x="2" y="2" width="17" height="7" rx="1.5" fill={c}/><rect x="21" y="3.5" width="1.5" height="4" rx="0.5" fill={c} fillOpacity="0.5"/></svg>
      </div>
    </div>
  );
}

// ────────────────────────────────────────────────────────────
// Tab bar — 5 tabs matching ContentView.swift
function TabBar({ active = 'home' }) {
  const tabs = [
    { id: 'home', label: 'ホーム', icon: '🏠' },
    { id: 'inventory', label: '在庫', icon: '🧊' },
    { id: 'record', label: '記録', icon: '＋', center: true },
    { id: 'search', label: '検索', icon: '🔍' },
    { id: 'mypage', label: 'マイページ', icon: '👤' },
  ];
  return (
    <div style={{
      position: 'absolute', bottom: 0, left: 0, right: 0,
      paddingTop: 8, paddingBottom: 22,
      background: 'rgba(255,255,255,0.96)',
      backdropFilter: 'blur(20px)',
      borderTop: `0.5px solid ${ML.border}`,
      display: 'flex', justifyContent: 'space-around', alignItems: 'center',
      fontFamily: ML_FONT,
    }}>
      {tabs.map(t => (
        <div key={t.id} style={{
          display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 3,
          color: active === t.id ? ML.primary : ML.textLight,
          minWidth: 50,
        }}>
          {t.center ? (
            <div style={{
              width: 38, height: 38, borderRadius: 19,
              background: ML.primary, color: '#fff',
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              fontSize: 22, fontWeight: 300, lineHeight: 1,
              marginTop: -8, marginBottom: -2,
              boxShadow: `0 4px 12px ${ML.primary}55`,
            }}>{t.icon}</div>
          ) : (
            <span style={{ fontSize: 22, lineHeight: 1, filter: active === t.id ? 'none' : 'grayscale(0.3) opacity(0.7)' }}>{t.icon}</span>
          )}
          <span style={{ fontSize: 10, fontWeight: active === t.id ? 600 : 500 }}>{t.label}</span>
        </div>
      ))}
    </div>
  );
}

// ────────────────────────────────────────────────────────────
// Reusable
function Chip({ children, active, color = ML.primary }) {
  return (
    <div style={{
      padding: '7px 14px', borderRadius: 999,
      fontSize: 12, fontWeight: 600,
      background: active ? color : ML.card,
      color: active ? '#fff' : ML.textLight,
      border: active ? 'none' : `1px solid ${ML.border}`,
      whiteSpace: 'nowrap',
    }}>{children}</div>
  );
}

function Card({ children, style = {}, pad = 16 }) {
  return (
    <div style={{
      background: ML.card, borderRadius: 16, padding: pad,
      boxShadow: '0 2px 8px rgba(0,0,0,0.05), 0 1px 2px rgba(0,0,0,0.03)',
      ...style,
    }}>{children}</div>
  );
}

function Section({ title, action, children }) {
  return (
    <div>
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: 12 }}>
        <div style={{ fontSize: 16, fontWeight: 700, color: ML.text }}>{title}</div>
        {action && <div style={{ fontSize: 12, fontWeight: 600, color: ML.primary }}>{action} ›</div>}
      </div>
      {children}
    </div>
  );
}

// Image placeholder — striped, with monospace label
function ImgPlaceholder({ w = '100%', h = 140, label = 'recipe photo', tone = 'warm', radius = 14 }) {
  const tones = {
    warm: ['#FFE8DE', '#FFD4C4'],
    green: ['#E8F5E9', '#C5E1A5'],
    mint: ['#E0F2F1', '#B2DFDB'],
    sand: ['#F5EFE6', '#E8DEC9'],
    sky: ['#E3F2FD', '#BBDEFB'],
  }[tone] || ['#FFE8DE', '#FFD4C4'];
  return (
    <div style={{
      width: w, height: h, borderRadius: radius,
      background: `repeating-linear-gradient(135deg, ${tones[0]} 0 10px, ${tones[1]} 10px 20px)`,
      display: 'flex', alignItems: 'center', justifyContent: 'center',
      position: 'relative', overflow: 'hidden',
    }}>
      <span style={{
        fontFamily: 'ui-monospace, "SF Mono", Menlo, monospace',
        fontSize: 10, color: 'rgba(0,0,0,0.45)',
        background: 'rgba(255,255,255,0.7)', padding: '2px 6px', borderRadius: 4,
      }}>{label}</span>
    </div>
  );
}

// Phone screen scaffold — bg + status bar + scrollable body + tab bar
function PhoneScreen({ children, tab = null, bg = ML.bg, dark = false }) {
  return (
    <div style={{
      width: '100%', height: '100%', background: bg,
      fontFamily: ML_FONT, color: ML.text,
      position: 'relative', overflow: 'hidden',
    }}>
      <PhoneBar dark={dark} />
      <div style={{
        position: 'absolute', top: 44, left: 0, right: 0,
        bottom: tab ? 78 : 0,
        overflowY: 'auto',
      }}>
        {children}
      </div>
      {tab && <TabBar active={tab} />}
    </div>
  );
}

Object.assign(window, { ML, ML_FONT, PhoneBar, TabBar, Chip, Card, Section, ImgPlaceholder, PhoneScreen });
