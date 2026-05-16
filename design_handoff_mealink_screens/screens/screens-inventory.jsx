// Inventory + Ingredient detail (Editorial Calm v2)

function InventoryScreen() {
  const items = [
    { name: '卵', name_en: 'Eggs', qty: '10', unit: '個', loc: '冷蔵', alert: false, exp: '7 days', expRaw: 7 },
    { name: '牛乳', name_en: 'Milk', qty: '500', unit: 'ml', loc: '冷蔵', alert: true, exp: '2 days', expRaw: 2 },
    { name: '鶏もも肉', name_en: 'Chicken thigh', qty: '300', unit: 'g', loc: '冷蔵', alert: false, exp: '3 days', expRaw: 3, multi: true },
    { name: '玉ねぎ', name_en: 'Onion', qty: '3', unit: '個', loc: '常温', alert: false, exp: '14 days', expRaw: 14 },
    { name: 'にんじん', name_en: 'Carrot', qty: '2', unit: '本', loc: '冷蔵', alert: false, exp: '10 days', expRaw: 10 },
    { name: 'キャベツ', name_en: 'Cabbage', qty: '½', unit: '個', loc: '冷蔵', alert: true, exp: 'Tomorrow', expRaw: 1 },
    { name: '豚バラ肉', name_en: 'Pork belly', qty: '200', unit: 'g', loc: '冷凍', alert: false, exp: '30 days', expRaw: 30 },
    { name: '米', name_en: 'Rice', qty: '2', unit: 'kg', loc: '常温', alert: false, exp: '—' },
  ];

  return (
    <PhoneScreen tab="inventory">
      {/* Header */}
      <div style={{ padding: '20px 22px 22px' }}>
        <Eyebrow>Inventory · 在庫</Eyebrow>
        <Display size={28} style={{ marginTop: 8 }}>冷蔵庫の<br/>中身。</Display>

        {/* Summary metrics */}
        <div style={{
          marginTop: 22, display: 'flex', gap: 28, alignItems: 'baseline',
          borderTop: `0.5px solid ${ML.hairline}`,
          borderBottom: `0.5px solid ${ML.hairline}`,
          padding: '16px 0',
        }}>
          <Metric value={items.length} label="Items" />
          <div style={{ width: 0.5, height: 32, background: ML.hairline }} />
          <Metric value={items.filter(i => i.alert).length} label="Expiring" />
          <div style={{ flex: 1 }} />
          <Eyebrow color={ML.ochre}>2 alerts</Eyebrow>
        </div>
      </div>

      {/* Filter — text tabs */}
      <div style={{ padding: '0 22px', display: 'flex', gap: 22, borderBottom: `0.5px solid ${ML.hairline}` }}>
        {[
          { l: 'All', n: items.length, a: true },
          { l: '冷蔵', n: 5 },
          { l: '冷凍', n: 1 },
          { l: '常温', n: 2 },
        ].map((f, i) => (
          <div key={i} style={{
            padding: '12px 0', display: 'flex', alignItems: 'baseline', gap: 6,
            borderBottom: f.a ? `1.5px solid ${ML.ink}` : '1.5px solid transparent',
            marginBottom: -0.5,
          }}>
            <span style={{ fontSize: 13, fontFamily: FONT_SANS, fontWeight: f.a ? 600 : 400, color: f.a ? ML.ink : ML.muted }}>{f.l}</span>
            <span style={{ fontSize: 10, fontFamily: FONT_NUM, color: f.a ? ML.sub : ML.muted }}>{f.n}</span>
          </div>
        ))}
      </div>

      {/* List */}
      <div style={{ padding: '0 22px 32px' }}>
        {items.map((it, i) => (
          <div key={i} style={{
            display: 'flex', gap: 16, alignItems: 'center',
            padding: '18px 0',
            borderBottom: i < items.length - 1 ? `0.5px solid ${ML.hairline}` : 'none',
          }}>
            <div style={{
              fontFamily: FONT_SERIF, fontSize: 22, fontWeight: 500,
              color: ML.muted, width: 28, letterSpacing: '-0.02em',
            }}>{String(i + 1).padStart(2, '0')}</div>
            <div style={{ flex: 1, minWidth: 0 }}>
              <div style={{ display: 'flex', alignItems: 'baseline', gap: 8 }}>
                <span style={{ fontFamily: FONT_SERIF, fontSize: 16, color: ML.ink }}>{it.name}</span>
                <span style={{ fontFamily: FONT_SANS, fontSize: 10, color: ML.muted, letterSpacing: 0.4, textTransform: 'uppercase' }}>{it.name_en}</span>
                {it.multi && <span style={{ fontFamily: FONT_NUM, fontSize: 10, color: ML.muted }}>· 2 spots</span>}
              </div>
              <div style={{ display: 'flex', gap: 12, marginTop: 4, fontFamily: FONT_NUM, fontSize: 11, color: ML.sub, letterSpacing: 0.3 }}>
                <span><b style={{ color: ML.ink, fontWeight: 500 }}>{it.qty}</b> {it.unit}</span>
                <span style={{ color: ML.hairlineStrong }}>·</span>
                <span style={{ color: it.alert ? ML.ochre : ML.sub, fontWeight: it.alert ? 600 : 400 }}>{it.exp}</span>
              </div>
            </div>
            {it.alert && <Icon name="alert" size={14} color={ML.ochre} stroke={1.4} />}
            <Icon name="chev" size={14} color={ML.muted} stroke={1.4} />
          </div>
        ))}
      </div>
    </PhoneScreen>
  );
}

// ────────────────────────────────────────────────────────────
function IngredientDetailScreen() {
  return (
    <PhoneScreen bg="rgba(0,0,0,0.4)">
      {/* dim background */}
      <div style={{ position: 'absolute', inset: 0, background: ML.bg, opacity: 0.35 }} />

      {/* sheet */}
      <div style={{
        position: 'absolute', bottom: 0, left: 0, right: 0,
        background: ML.bg, borderRadius: '12px 12px 0 0',
        padding: '14px 22px 32px',
        maxHeight: '88%', overflowY: 'auto',
        borderTop: `0.5px solid ${ML.hairlineStrong}`,
      }}>
        <div style={{ width: 32, height: 3, background: ML.hairlineStrong, borderRadius: 2, margin: '0 auto 18px' }} />

        {/* Hero */}
        <Eyebrow>02 · Milk</Eyebrow>
        <Display size={26} style={{ marginTop: 8 }}>牛乳</Display>
        <div style={{ display: 'flex', alignItems: 'center', gap: 16, marginTop: 12 }}>
          <span style={{ fontFamily: FONT_NUM, fontSize: 13, color: ML.sub }}>
            <b style={{ color: ML.ink, fontFamily: FONT_NUM, fontWeight: 500 }}>500</b> ml · 1 spot
          </span>
          <span style={{ color: ML.hairlineStrong }}>|</span>
          <Tag tone="ochre">2 days left</Tag>
        </div>

        <div style={{ marginTop: 24, paddingTop: 18, borderTop: `0.5px solid ${ML.hairline}` }}>
          <Eyebrow>Record</Eyebrow>
          <div style={{ marginTop: 12, display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between' }}>
            <div>
              <div style={{ fontFamily: FONT_SERIF, fontSize: 15, color: ML.ink }}>500ml · 冷蔵</div>
              <div style={{ fontFamily: FONT_NUM, fontSize: 11, color: ML.sub, marginTop: 4 }}>Expires 2026 / 05 / 18</div>
            </div>
            <div style={{ display: 'flex', gap: 14 }}>
              <Icon name="edit" size={18} color={ML.ink} stroke={1.4} />
              <Icon name="trash" size={18} color={ML.clay} stroke={1.4} />
            </div>
          </div>
        </div>

        <div style={{ marginTop: 24, paddingTop: 18, borderTop: `0.5px solid ${ML.hairline}` }}>
          <SectionHead eyebrow="Use it in" title="作れるレシピ" action="More" />
          <div style={{ display: 'flex', gap: 12, overflowX: 'auto', paddingBottom: 4 }}>
            {[
              { n: 'フレンチトースト', t: 'warm' },
              { n: 'ホワイトソース', t: 'sand' },
              { n: 'ミルクプリン', t: 'rose' },
            ].map((r, i) => (
              <div key={i} style={{ minWidth: 130, flexShrink: 0 }}>
                <ImgPlaceholder w={130} h={88} radius={4} tone={r.t} label="" />
                <div style={{ fontFamily: FONT_SERIF, fontSize: 13, color: ML.ink, marginTop: 8 }}>{r.n}</div>
                <div style={{ fontFamily: FONT_SANS, fontSize: 9, color: ML.sage, fontWeight: 600, letterSpacing: 1, marginTop: 4, textTransform: 'uppercase' }}>○ Ready</div>
              </div>
            ))}
          </div>
        </div>

        <div style={{ marginTop: 28 }}>
          <ButtonPrimary>この食材を追加</ButtonPrimary>
        </div>
      </div>
    </PhoneScreen>
  );
}

Object.assign(window, { InventoryScreen, IngredientDetailScreen });
