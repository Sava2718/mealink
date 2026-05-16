// MEALINK v2 — Editorial Calm design tokens

const ML = {
  // Surfaces — ivory paper base
  bg: '#F5F1EA',          // ivory
  surface: '#FBF8F2',     // warm white (cards / sheets)
  surfaceSunken: '#EFEAE0',

  // Ink
  ink: '#1F1A15',         // primary text
  inkSoft: '#3D352C',
  sub: '#7A6E60',         // secondary text
  muted: '#A39685',       // tertiary
  hairline: 'rgba(31,26,21,0.10)',
  hairlineStrong: 'rgba(31,26,21,0.18)',

  // Accents — calm, earthy
  accent: '#B85433',      // terracotta (primary action)
  accentSoft: '#E8D3C5',  // bg tint for primary
  sage: '#6F8159',        // success / "can cook"
  sageSoft: '#DDE3D2',
  ochre: '#B8861F',       // warning
  ochreSoft: '#EBDCB8',
  clay: '#A0413A',        // danger
  claySoft: '#E8CFC8',

  // Tab bar
  tabActive: '#1F1A15',
  tabInactive: '#A39685',
};

const FONT_SERIF = '"Noto Serif JP", "Hiragino Mincho ProN", "YuMincho", "Times New Roman", serif';
const FONT_SANS  = '"Hiragino Sans", "Hiragino Kaku Gothic ProN", -apple-system, BlinkMacSystemFont, "Helvetica Neue", sans-serif';
const FONT_NUM   = '"SF Pro Display", -apple-system, "Helvetica Neue", sans-serif';
const FONT_MONO  = '"SF Mono", ui-monospace, Menlo, monospace';

// ────────────────────────────────────────────────────────────
// Status bar
function PhoneBar({ time = '9:41' }) {
  return (
    <div style={{
      display: 'flex', alignItems: 'center', justifyContent: 'space-between',
      padding: '14px 28px 8px', fontFamily: FONT_NUM,
    }}>
      <span style={{ fontWeight: 600, fontSize: 15, color: ML.ink, letterSpacing: -0.3 }}>{time}</span>
      <div style={{ display: 'flex', gap: 6, alignItems: 'center' }}>
        <svg width="17" height="10" viewBox="0 0 17 10"><g fill={ML.ink}>
          <rect x="0" y="6" width="3" height="4" rx="0.6"/>
          <rect x="4.5" y="4" width="3" height="6" rx="0.6"/>
          <rect x="9" y="2" width="3" height="8" rx="0.6"/>
          <rect x="13.5" y="0" width="3" height="10" rx="0.6"/>
        </g></svg>
        <svg width="24" height="11" viewBox="0 0 24 11"><rect x="0.5" y="0.5" width="20" height="10" rx="2.5" stroke={ML.ink} strokeOpacity="0.5" fill="none"/><rect x="2" y="2" width="17" height="7" rx="1" fill={ML.ink}/><rect x="21" y="3.5" width="1.5" height="4" rx="0.5" fill={ML.ink} fillOpacity="0.5"/></svg>
      </div>
    </div>
  );
}

// ────────────────────────────────────────────────────────────
// Tab bar — minimal line icons + text
function Icon({ name, size = 22, color = 'currentColor', stroke = 1.5 }) {
  const props = { width: size, height: size, viewBox: '0 0 24 24', fill: 'none', stroke: color, strokeWidth: stroke, strokeLinecap: 'round', strokeLinejoin: 'round' };
  switch (name) {
    case 'home':
      return <svg {...props}><path d="M3 11.5L12 4l9 7.5V20a1 1 0 0 1-1 1h-5v-6h-6v6H4a1 1 0 0 1-1-1z"/></svg>;
    case 'inv':
      return <svg {...props}><rect x="4" y="3" width="16" height="18" rx="1.5"/><line x1="4" y1="11" x2="20" y2="11"/><line x1="8" y1="7" x2="8" y2="7.01"/><line x1="8" y1="15" x2="8" y2="15.01"/></svg>;
    case 'plus':
      return <svg {...props}><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg>;
    case 'search':
      return <svg {...props}><circle cx="11" cy="11" r="7"/><line x1="16.5" y1="16.5" x2="21" y2="21"/></svg>;
    case 'user':
      return <svg {...props}><circle cx="12" cy="8" r="4"/><path d="M4 21c0-4.4 3.6-8 8-8s8 3.6 8 8"/></svg>;
    case 'chev':
      return <svg {...props}><polyline points="9 6 15 12 9 18"/></svg>;
    case 'back':
      return <svg {...props}><polyline points="15 6 9 12 15 18"/></svg>;
    case 'close':
      return <svg {...props}><line x1="6" y1="6" x2="18" y2="18"/><line x1="6" y1="18" x2="18" y2="6"/></svg>;
    case 'clock':
      return <svg {...props}><circle cx="12" cy="12" r="9"/><polyline points="12 7 12 12 15 14"/></svg>;
    case 'people':
      return <svg {...props}><circle cx="12" cy="9" r="3.5"/><path d="M5 20c0-3.3 3.1-6 7-6s7 2.7 7 6"/></svg>;
    case 'check':
      return <svg {...props}><polyline points="5 12 10 17 19 7"/></svg>;
    case 'minus':
      return <svg {...props}><line x1="5" y1="12" x2="19" y2="12"/></svg>;
    case 'trash':
      return <svg {...props}><polyline points="4 7 20 7"/><path d="M6 7l1 13a1 1 0 0 0 1 1h8a1 1 0 0 0 1-1l1-13"/><path d="M9 7V4h6v3"/></svg>;
    case 'alert':
      return <svg {...props}><circle cx="12" cy="12" r="9"/><line x1="12" y1="8" x2="12" y2="13"/><line x1="12" y1="16" x2="12" y2="16.01"/></svg>;
    case 'flame':
      return <svg {...props}><path d="M12 3c2 4 5 5 5 9a5 5 0 1 1-10 0c0-2 1-3 2-4 1 1 1 2 3-5z"/></svg>;
    case 'calendar':
      return <svg {...props}><rect x="3.5" y="5" width="17" height="15" rx="1.5"/><line x1="3.5" y1="10" x2="20.5" y2="10"/><line x1="8" y1="3" x2="8" y2="6"/><line x1="16" y1="3" x2="16" y2="6"/></svg>;
    case 'gear':
      return <svg {...props}><circle cx="12" cy="12" r="3"/><path d="M19 12a7 7 0 0 0-.1-1.2l2-1.6-2-3.4-2.4.9a7 7 0 0 0-2-1.2L14 3h-4l-.5 2.5a7 7 0 0 0-2 1.2l-2.4-.9-2 3.4 2 1.6A7 7 0 0 0 5 12a7 7 0 0 0 .1 1.2l-2 1.6 2 3.4 2.4-.9a7 7 0 0 0 2 1.2L10 21h4l.5-2.5a7 7 0 0 0 2-1.2l2.4.9 2-3.4-2-1.6c0-.4.1-.8.1-1.2z"/></svg>;
    case 'fridge':
      return <svg {...props}><rect x="6" y="3" width="12" height="18" rx="1"/><line x1="6" y1="11" x2="18" y2="11"/><line x1="8.5" y1="7" x2="8.5" y2="8.5"/><line x1="8.5" y1="14" x2="8.5" y2="16"/></svg>;
    case 'snow':
      return <svg {...props}><line x1="12" y1="3" x2="12" y2="21"/><line x1="3" y1="12" x2="21" y2="12"/><line x1="5.5" y1="5.5" x2="18.5" y2="18.5"/><line x1="18.5" y1="5.5" x2="5.5" y2="18.5"/></svg>;
    case 'box':
      return <svg {...props}><rect x="3" y="6" width="18" height="14" rx="1"/><line x1="3" y1="10" x2="21" y2="10"/></svg>;
    case 'cam':
      return <svg {...props}><path d="M4 8a2 2 0 0 1 2-2h2l1.5-2h5L16 6h2a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2z"/><circle cx="12" cy="13" r="3.5"/></svg>;
    case 'edit':
      return <svg {...props}><path d="M4 20h4l10-10-4-4L4 16z"/><line x1="14" y1="6" x2="18" y2="10"/></svg>;
    case 'cloud':
      return <svg {...props}><path d="M6 18a4 4 0 0 1 1-7.9 6 6 0 0 1 11.7 1.7A3.5 3.5 0 0 1 18 18z"/><polyline points="12 13 12 8"/><polyline points="9.5 10.5 12 8 14.5 10.5"/></svg>;
    case 'heart':
      return <svg {...props}><path d="M12 20s-7-4.5-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.5-7 10-7 10z"/></svg>;
    default:
      return null;
  }
}

function TabBar({ active = 'home' }) {
  const tabs = [
    { id: 'home', label: 'ホーム', icon: 'home' },
    { id: 'inventory', label: '在庫', icon: 'fridge' },
    { id: 'record', label: '記録', icon: 'plus', center: true },
    { id: 'search', label: '検索', icon: 'search' },
    { id: 'mypage', label: 'マイ', icon: 'user' },
  ];
  return (
    <div style={{
      position: 'absolute', bottom: 0, left: 0, right: 0,
      paddingTop: 10, paddingBottom: 24,
      background: ML.surface,
      borderTop: `0.5px solid ${ML.hairline}`,
      display: 'flex', justifyContent: 'space-around', alignItems: 'center',
      fontFamily: FONT_SANS,
    }}>
      {tabs.map(t => (
        <div key={t.id} style={{
          display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4,
          color: active === t.id ? ML.tabActive : ML.tabInactive,
          minWidth: 48,
        }}>
          {t.center ? (
            <div style={{
              width: 40, height: 40, borderRadius: 20,
              background: ML.ink, color: ML.bg,
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              marginTop: -10, marginBottom: -4,
            }}>
              <Icon name="plus" size={20} color={ML.bg} stroke={2} />
            </div>
          ) : (
            <Icon name={t.icon} size={22} color={active === t.id ? ML.tabActive : ML.tabInactive} stroke={active === t.id ? 1.8 : 1.4} />
          )}
          <span style={{ fontSize: 10, fontWeight: active === t.id ? 600 : 400, letterSpacing: 0.3 }}>{t.label}</span>
        </div>
      ))}
    </div>
  );
}

// ────────────────────────────────────────────────────────────
// Small caps eyebrow label
function Eyebrow({ children, color }) {
  return (
    <div style={{
      fontFamily: FONT_SANS,
      fontSize: 10, fontWeight: 600,
      letterSpacing: 1.6, textTransform: 'uppercase',
      color: color || ML.sub,
    }}>{children}</div>
  );
}

// Display heading (serif)
function Display({ children, size = 28, style = {} }) {
  return (
    <h1 style={{
      fontFamily: FONT_SERIF,
      fontSize: size, fontWeight: 500, lineHeight: 1.25,
      letterSpacing: '0.02em',
      margin: 0, color: ML.ink,
      ...style,
    }}>{children}</h1>
  );
}

// Section header with horizontal rule
function SectionHead({ eyebrow, title, action }) {
  return (
    <div style={{ marginBottom: 14 }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline' }}>
        <div>
          {eyebrow && <Eyebrow>{eyebrow}</Eyebrow>}
          {title && <div style={{ fontFamily: FONT_SERIF, fontSize: 18, fontWeight: 500, color: ML.ink, marginTop: eyebrow ? 4 : 0 }}>{title}</div>}
        </div>
        {action && <div style={{ fontFamily: FONT_SANS, fontSize: 12, fontWeight: 500, color: ML.ink, borderBottom: `1px solid ${ML.ink}` }}>{action}</div>}
      </div>
    </div>
  );
}

// Card surface (no shadow, hairline border)
function Card({ children, style = {}, pad = 18, bordered = true }) {
  return (
    <div style={{
      background: ML.surface,
      borderRadius: 8, padding: pad,
      border: bordered ? `0.5px solid ${ML.hairline}` : 'none',
      ...style,
    }}>{children}</div>
  );
}

// Hairline divider
function Hairline({ inset = 0, color = ML.hairline }) {
  return <div style={{ height: 0.5, background: color, marginLeft: inset, marginRight: inset }} />;
}

// Numeric metric (cook time, score etc) — serif large
function Metric({ value, label, align = 'left' }) {
  return (
    <div style={{ textAlign: align }}>
      <div style={{ fontFamily: FONT_SERIF, fontSize: 32, fontWeight: 500, color: ML.ink, lineHeight: 1, letterSpacing: '-0.01em' }}>{value}</div>
      <Eyebrow>{label}</Eyebrow>
    </div>
  );
}

// Tag — flat, no rounded pill (slight radius)
function Tag({ children, tone = 'default' }) {
  const tones = {
    default: { bg: 'transparent', color: ML.sub, border: ML.hairlineStrong },
    sage: { bg: 'transparent', color: ML.sage, border: ML.sage },
    ochre: { bg: 'transparent', color: ML.ochre, border: ML.ochre },
    clay: { bg: 'transparent', color: ML.clay, border: ML.clay },
    ink: { bg: ML.ink, color: ML.bg, border: ML.ink },
  };
  const t = tones[tone] || tones.default;
  return (
    <span style={{
      display: 'inline-flex', alignItems: 'center', gap: 4,
      fontFamily: FONT_SANS, fontSize: 10, fontWeight: 600,
      letterSpacing: 0.5, textTransform: 'uppercase',
      padding: '3px 7px', borderRadius: 3,
      background: t.bg, color: t.color,
      border: `0.5px solid ${t.border}`,
    }}>{children}</span>
  );
}

// Image placeholder — neutral, no stripes
function ImgPlaceholder({ w = '100%', h = 140, label = 'photo', tone = 'warm', radius = 4 }) {
  const tones = {
    warm: '#E8DCC8',
    sage: '#D6DCC8',
    rose: '#E8D3C5',
    sky:  '#D2DBE0',
    sand: '#DDD2BD',
    ink:  '#3D352C',
  };
  const bg = tones[tone] || tones.warm;
  return (
    <div style={{
      width: w, height: h, borderRadius: radius, background: bg,
      display: 'flex', alignItems: 'flex-end', justifyContent: 'flex-start',
      position: 'relative', overflow: 'hidden',
    }}>
      <div style={{
        fontFamily: FONT_MONO, fontSize: 9,
        color: 'rgba(31,26,21,0.45)',
        padding: '6px 8px', letterSpacing: 0.3,
      }}>{label}</div>
    </div>
  );
}

// Primary button (ink)
function ButtonPrimary({ children, full = true, style = {} }) {
  return (
    <button style={{
      width: full ? '100%' : 'auto',
      padding: '14px 22px',
      background: ML.ink, color: ML.bg,
      border: 'none', borderRadius: 4,
      fontFamily: FONT_SANS, fontSize: 13, fontWeight: 600,
      letterSpacing: 0.8, textTransform: 'uppercase',
      cursor: 'pointer',
      ...style,
    }}>{children}</button>
  );
}

function ButtonGhost({ children, full = false, style = {} }) {
  return (
    <button style={{
      width: full ? '100%' : 'auto',
      padding: '13px 22px',
      background: 'transparent', color: ML.ink,
      border: `0.5px solid ${ML.ink}`, borderRadius: 4,
      fontFamily: FONT_SANS, fontSize: 13, fontWeight: 500,
      letterSpacing: 0.8, textTransform: 'uppercase',
      cursor: 'pointer',
      ...style,
    }}>{children}</button>
  );
}

// Phone screen scaffold
function PhoneScreen({ children, tab = null, bg = ML.bg }) {
  return (
    <div style={{
      width: '100%', height: '100%', background: bg,
      fontFamily: FONT_SANS, color: ML.ink,
      position: 'relative', overflow: 'hidden',
    }}>
      <PhoneBar />
      <div style={{
        position: 'absolute', top: 44, left: 0, right: 0,
        bottom: tab ? 80 : 0,
        overflowY: 'auto',
      }}>
        {children}
      </div>
      {tab && <TabBar active={tab} />}
    </div>
  );
}

Object.assign(window, {
  ML, FONT_SERIF, FONT_SANS, FONT_NUM, FONT_MONO,
  PhoneBar, TabBar, Icon,
  Eyebrow, Display, SectionHead, Card, Hairline, Metric, Tag,
  ImgPlaceholder, ButtonPrimary, ButtonGhost, PhoneScreen,
});
