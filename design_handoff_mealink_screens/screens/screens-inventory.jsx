// Inventory tab + Ingredient detail sheet

function InventoryScreen() {
  const items = [
    { emoji: '🥚', name: '卵', qty: '10個', loc: '冷蔵', alert: false, exp: 'あと7日' },
    { emoji: '🥛', name: '牛乳', qty: '500ml', loc: '冷蔵', alert: true, exp: 'あと2日' },
    { emoji: '🍗', name: '鶏もも肉', qty: '300g', loc: '冷蔵', alert: false, exp: 'あと3日', multi: true },
    { emoji: '🧅', name: '玉ねぎ', qty: '3個', loc: '常温', alert: false, exp: 'あと14日' },
    { emoji: '🥕', name: 'にんじん', qty: '2本', loc: '冷蔵', alert: false, exp: 'あと10日' },
    { emoji: '🥬', name: 'キャベツ', qty: '1/2個', loc: '冷蔵', alert: true, exp: '明日' },
    { emoji: '🥩', name: '豚バラ肉', qty: '200g', loc: '冷凍', alert: false, exp: 'あと30日' },
    { emoji: '🍚', name: '米', qty: '2kg', loc: '常温', alert: false, exp: '—' },
  ];
  return (
    <PhoneScreen tab="inventory">
      <div style={{ padding: '20px 16px 24px' }}>
        <div style={{ fontSize: 24, fontWeight: 800 }}>冷蔵庫の中身</div>

        {/* Filter chips */}
        <div style={{ display: 'flex', gap: 8, marginTop: 16, overflowX: 'auto' }}>
          <Chip active>🦴 すべて</Chip>
          <Chip>❄️ 冷蔵</Chip>
          <Chip>🧊 冷凍</Chip>
          <Chip>🏠 常温</Chip>
        </div>

        {/* Summary */}
        <Card style={{ marginTop: 16, display: 'flex', alignItems: 'center', padding: '18px 0' }}>
          <div style={{ flex: 1, textAlign: 'center' }}>
            <div style={{ fontSize: 28, fontWeight: 800 }}>{items.length}</div>
            <div style={{ fontSize: 11, color: ML.textLight }}>アイテム</div>
          </div>
          <div style={{ width: 1, height: 36, background: ML.border }} />
          <div style={{ flex: 1, textAlign: 'center' }}>
            <div style={{ fontSize: 28, fontWeight: 800, color: ML.warning }}>{items.filter(i => i.alert).length}</div>
            <div style={{ fontSize: 11, color: ML.textLight }}>期限間近</div>
          </div>
        </Card>

        {/* List */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: 10, marginTop: 16 }}>
          {items.map((it, i) => (
            <Card key={i} pad={12} style={{ display: 'flex', gap: 12, alignItems: 'center' }}>
              <div style={{
                width: 50, height: 50, background: ML.bg, borderRadius: 10,
                display: 'flex', alignItems: 'center', justifyContent: 'center',
                fontSize: 26,
              }}>{it.emoji}</div>
              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ display: 'flex', gap: 6, alignItems: 'center' }}>
                  <span style={{ fontSize: 14, fontWeight: 600 }}>{it.name}</span>
                  {it.multi && <span style={{ fontSize: 10, color: ML.textLight, background: ML.bg, padding: '1px 6px', borderRadius: 4 }}>2箇所</span>}
                  {it.alert && <span style={{ color: ML.warning, fontSize: 12 }}>⚠️</span>}
                </div>
                <div style={{ fontSize: 13, color: ML.textLight, marginTop: 2 }}>{it.qty}</div>
                <div style={{ fontSize: 11, color: it.alert ? ML.warning : ML.textLight, marginTop: 2 }}>期限: {it.exp}</div>
              </div>
              <div style={{ fontSize: 16, color: ML.textLight }}>›</div>
            </Card>
          ))}
        </div>
      </div>
    </PhoneScreen>
  );
}

// Ingredient detail sheet (bottom sheet style — full screen for this mock)
function IngredientDetailScreen() {
  return (
    <PhoneScreen bg="rgba(0,0,0,0.5)">
      {/* Dimmed bg shows underlying inventory list — render an inventory-ish background */}
      <div style={{
        position: 'absolute', inset: 0, background: ML.bg, opacity: 0.4,
      }} />
      <div style={{
        position: 'absolute', bottom: 0, left: 0, right: 0,
        background: ML.card, borderRadius: '24px 24px 0 0',
        padding: '12px 20px 28px',
        maxHeight: '88%', overflowY: 'auto',
      }}>
        <div style={{ width: 40, height: 4, background: ML.border, borderRadius: 2, margin: '0 auto 16px' }} />

        <div style={{ display: 'flex', gap: 14, alignItems: 'center' }}>
          <div style={{
            width: 64, height: 64, background: ML.bg, borderRadius: 14,
            display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 36,
          }}>🥛</div>
          <div style={{ flex: 1 }}>
            <div style={{ fontSize: 20, fontWeight: 700 }}>牛乳</div>
            <div style={{ fontSize: 12, color: ML.textLight, marginTop: 2 }}>合計 500ml · 1箇所</div>
          </div>
          <div style={{
            background: '#FFE0B2', color: '#D84315',
            padding: '6px 12px', borderRadius: 999,
            fontSize: 11, fontWeight: 700,
          }}>⚠️ あと2日</div>
        </div>

        <div style={{ marginTop: 20, fontSize: 13, fontWeight: 700, color: ML.textLight }}>記録</div>
        <Card style={{ marginTop: 8 }} pad={14}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <div>
              <div style={{ fontSize: 14, fontWeight: 600 }}>500ml</div>
              <div style={{ fontSize: 11, color: ML.textLight, marginTop: 2 }}>❄️ 冷蔵 · 2026/05/18 まで</div>
            </div>
            <div style={{ display: 'flex', gap: 8 }}>
              <button style={{ padding: '6px 10px', background: ML.bg, border: `1px solid ${ML.border}`, borderRadius: 8, fontSize: 11, fontWeight: 600 }}>編集</button>
              <button style={{ padding: '6px 10px', background: 'transparent', border: `1px solid ${ML.danger}`, color: ML.danger, borderRadius: 8, fontSize: 11, fontWeight: 600 }}>削除</button>
            </div>
          </div>
        </Card>

        <div style={{ marginTop: 20, fontSize: 13, fontWeight: 700, color: ML.textLight }}>これを使うレシピ</div>
        <div style={{ display: 'flex', gap: 10, marginTop: 10, overflowX: 'auto', paddingBottom: 4 }}>
          {['フレンチトースト', 'ホワイトソース', 'ミルクプリン'].map((n, i) => (
            <div key={i} style={{ minWidth: 130 }}>
              <ImgPlaceholder w={130} h={80} radius={10} tone={['warm','green','sand'][i]} label="" />
              <div style={{ fontSize: 12, fontWeight: 600, marginTop: 6 }}>{n}</div>
              <div style={{ fontSize: 10, color: ML.success, fontWeight: 600, marginTop: 2 }}>✓ 作れる</div>
            </div>
          ))}
        </div>

        <button style={{
          marginTop: 20, width: '100%', padding: '14px',
          background: ML.primary, color: '#fff', border: 'none',
          borderRadius: 12, fontSize: 14, fontWeight: 700,
        }}>+ この食材を追加</button>
      </div>
    </PhoneScreen>
  );
}

Object.assign(window, { InventoryScreen, IngredientDetailScreen });
