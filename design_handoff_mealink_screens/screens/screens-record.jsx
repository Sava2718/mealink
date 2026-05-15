// Record (input) tab + Manual input

function RecordScreen() {
  const quicks = [
    { e: '🥚', n: '卵' }, { e: '🥛', n: '牛乳' }, { e: '🍚', n: '米' }, { e: '🍗', n: '鶏肉' },
    { e: '🥩', n: '豚肉' }, { e: '🧅', n: '玉ねぎ' }, { e: '🥕', n: 'にんじん' }, { e: '🥬', n: 'キャベツ' },
  ];
  const actions = [
    { color: '#56ACC7', icon: '📷', title: 'レシートを撮影', desc: 'レシート画像から在庫を更新します', cta: '撮影する' },
    { color: '#68C29E', icon: '✏️', title: '食材を手入力', desc: '商品名と数量を入力して在庫に追加', cta: '追加する' },
    { color: '#F3A16E', icon: '☁️', title: 'ネットスーパー履歴を取り込み', desc: 'CSVやスクショをアップロード（デモ）', cta: 'アップロード' },
  ];
  return (
    <PhoneScreen tab="record">
      <div style={{ padding: '20px 16px 24px' }}>
        <div style={{ fontSize: 24, fontWeight: 800 }}>食材を追加</div>

        <div style={{ marginTop: 20, fontSize: 14, fontWeight: 700 }}>よく使う食材</div>
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 10, marginTop: 10 }}>
          {quicks.map((q, i) => (
            <div key={i} style={{
              background: ML.card, borderRadius: 12, padding: '12px 4px',
              display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4,
              boxShadow: '0 1px 3px rgba(0,0,0,0.04)',
            }}>
              <div style={{ fontSize: 24 }}>{q.e}</div>
              <div style={{ fontSize: 11, color: ML.text }}>{q.n}</div>
            </div>
          ))}
        </div>

        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, marginTop: 24 }}>
          {actions.map((a, i) => (
            <div key={i} style={{
              background: ML.card, borderRadius: 16, padding: 16,
              display: 'flex', gap: 14, alignItems: 'center',
              boxShadow: '0 2px 8px rgba(0,0,0,0.05)',
            }}>
              <div style={{
                width: 48, height: 48, borderRadius: 12,
                background: a.color, display: 'flex',
                alignItems: 'center', justifyContent: 'center',
                fontSize: 22,
              }}>{a.icon}</div>
              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ fontSize: 14, fontWeight: 700 }}>{a.title}</div>
                <div style={{ fontSize: 11, color: ML.textLight, marginTop: 2 }}>{a.desc}</div>
              </div>
              <button style={{
                padding: '8px 12px', background: a.color, color: '#fff',
                border: 'none', borderRadius: 8, fontSize: 11, fontWeight: 700,
                whiteSpace: 'nowrap',
              }}>{a.cta}</button>
            </div>
          ))}
        </div>
      </div>
    </PhoneScreen>
  );
}

// Inline form card (after tapping a quick add) — also represents manual input form
function ManualInputScreen() {
  return (
    <PhoneScreen tab="record">
      <div style={{ padding: '20px 16px 24px' }}>
        <div style={{ fontSize: 24, fontWeight: 800 }}>食材を追加</div>

        <div style={{ marginTop: 20, fontSize: 14, fontWeight: 700 }}>よく使う食材</div>
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 10, marginTop: 10 }}>
          {[{e:'🥚',n:'卵',sel:true},{e:'🥛',n:'牛乳'},{e:'🍚',n:'米'},{e:'🍗',n:'鶏肉'}].map((q, i) => (
            <div key={i} style={{
              background: q.sel ? ML.primaryLight : ML.card,
              border: q.sel ? `2px solid ${ML.primary}` : 'none',
              borderRadius: 12, padding: '10px 4px',
              display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4,
            }}>
              <div style={{ fontSize: 24 }}>{q.e}</div>
              <div style={{ fontSize: 11, color: q.sel ? ML.primary : ML.text, fontWeight: q.sel ? 700 : 400 }}>{q.n}</div>
            </div>
          ))}
        </div>

        {/* Inline form */}
        <Card style={{ marginTop: 20 }} pad={18}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 14 }}>
            <div style={{ fontSize: 15, fontWeight: 700 }}>食材情報</div>
            <div style={{ color: ML.textLight, fontSize: 20 }}>×</div>
          </div>

          {/* name */}
          <div style={{ fontSize: 12, fontWeight: 600, marginBottom: 6 }}>食材名</div>
          <div style={{ background: ML.bg, border: `1px solid ${ML.border}`, borderRadius: 10, padding: '12px 14px', fontSize: 14 }}>卵</div>

          {/* quantity + unit */}
          <div style={{ display: 'flex', gap: 10, marginTop: 12 }}>
            <div style={{ flex: 1 }}>
              <div style={{ fontSize: 12, fontWeight: 600, marginBottom: 6 }}>数量</div>
              <div style={{ background: ML.bg, border: `1px solid ${ML.border}`, borderRadius: 10, padding: '12px 14px', fontSize: 14 }}>10</div>
            </div>
            <div style={{ width: 100 }}>
              <div style={{ fontSize: 12, fontWeight: 600, marginBottom: 6 }}>単位</div>
              <div style={{ background: ML.bg, border: `1px solid ${ML.border}`, borderRadius: 10, padding: '12px 14px', fontSize: 14, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                <span>個</span><span style={{ color: ML.textLight, fontSize: 11 }}>▾</span>
              </div>
            </div>
          </div>

          {/* location */}
          <div style={{ fontSize: 12, fontWeight: 600, marginBottom: 6, marginTop: 12 }}>保管場所</div>
          <div style={{ display: 'flex', gap: 8 }}>
            {[
              { l: '冷蔵', e: '❄️', sel: true },
              { l: '冷凍', e: '🧊' },
              { l: '常温', e: '🏠' },
            ].map((p, i) => (
              <div key={i} style={{
                flex: 1, padding: '12px 4px', borderRadius: 10,
                background: p.sel ? ML.primaryLight : 'transparent',
                border: p.sel ? `1px solid ${ML.primary}` : `1px solid ${ML.border}`,
                color: p.sel ? ML.primary : ML.textLight,
                textAlign: 'center',
              }}>
                <div style={{ fontSize: 18 }}>{p.e}</div>
                <div style={{ fontSize: 11, fontWeight: 600, marginTop: 2 }}>{p.l}</div>
              </div>
            ))}
          </div>

          {/* expiry */}
          <div style={{ fontSize: 12, fontWeight: 600, marginBottom: 6, marginTop: 12 }}>賞味期限（任意）</div>
          <div style={{ background: ML.bg, border: `1px solid ${ML.border}`, borderRadius: 10, padding: '12px 14px', fontSize: 14, color: ML.textLight }}>2026-05-23</div>

          {/* submit */}
          <button style={{
            marginTop: 18, width: '100%', padding: 14,
            background: ML.primary, color: '#fff', border: 'none',
            borderRadius: 12, fontSize: 15, fontWeight: 700,
            boxShadow: `0 6px 16px ${ML.primary}40`,
          }}>追加する</button>
        </Card>
      </div>
    </PhoneScreen>
  );
}

Object.assign(window, { RecordScreen, ManualInputScreen });
