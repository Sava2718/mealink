// Record + Manual input (Editorial Calm v2)

function RecordScreen() {
  const quicks = [
    { n: '卵', en: 'Eggs' },
    { n: '牛乳', en: 'Milk' },
    { n: '米', en: 'Rice' },
    { n: '鶏肉', en: 'Chicken' },
    { n: '豚肉', en: 'Pork' },
    { n: '玉ねぎ', en: 'Onion' },
    { n: 'にんじん', en: 'Carrot' },
    { n: 'キャベツ', en: 'Cabbage' },
  ];

  return (
    <PhoneScreen tab="record">
      <div style={{ padding: '20px 22px 22px' }}>
        <Eyebrow>Record · 記録</Eyebrow>
        <Display size={28} style={{ marginTop: 8 }}>食材を<br/>追加する。</Display>
      </div>

      <Hairline />

      {/* Quick adds */}
      <div style={{ padding: '24px 22px 0' }}>
        <SectionHead eyebrow="Quick add" title="よく使う食材" />
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 0, borderTop: `0.5px solid ${ML.hairline}`, borderLeft: `0.5px solid ${ML.hairline}` }}>
          {quicks.map((q, i) => (
            <div key={i} style={{
              padding: '14px 6px',
              borderRight: `0.5px solid ${ML.hairline}`,
              borderBottom: `0.5px solid ${ML.hairline}`,
              textAlign: 'center',
            }}>
              <div style={{ fontFamily: FONT_SERIF, fontSize: 15, color: ML.ink }}>{q.n}</div>
              <div style={{ fontFamily: FONT_SANS, fontSize: 9, color: ML.muted, letterSpacing: 0.5, textTransform: 'uppercase', marginTop: 4 }}>{q.en}</div>
            </div>
          ))}
        </div>
      </div>

      {/* Action methods */}
      <div style={{ padding: '32px 22px 36px' }}>
        <SectionHead eyebrow="Methods" title="その他の追加方法" />
        {[
          { icon: 'cam', title: 'レシートを撮影', en: 'Photograph receipt', desc: 'OCRで自動的に在庫を更新', soon: true },
          { icon: 'edit', title: '食材を手入力', en: 'Manual entry', desc: '商品名と数量を直接入力' },
          { icon: 'cloud', title: 'ネットスーパー履歴', en: 'Import from online', desc: 'CSVやスクショから取り込み', soon: true },
        ].map((a, i, arr) => (
          <div key={i} style={{
            display: 'flex', gap: 16, alignItems: 'center',
            padding: '18px 0',
            borderBottom: i < arr.length - 1 ? `0.5px solid ${ML.hairline}` : 'none',
          }}>
            <div style={{
              width: 40, height: 40, borderRadius: 4,
              border: `0.5px solid ${ML.hairlineStrong}`,
              display: 'flex', alignItems: 'center', justifyContent: 'center',
            }}>
              <Icon name={a.icon} size={20} color={ML.ink} stroke={1.4} />
            </div>
            <div style={{ flex: 1, minWidth: 0 }}>
              <div style={{ display: 'flex', alignItems: 'baseline', gap: 8 }}>
                <span style={{ fontFamily: FONT_SERIF, fontSize: 15, color: ML.ink }}>{a.title}</span>
                {a.soon && <Tag>Soon</Tag>}
              </div>
              <div style={{ fontFamily: FONT_SANS, fontSize: 11, color: ML.sub, marginTop: 2 }}>{a.desc}</div>
            </div>
            <Icon name="chev" size={16} color={ML.muted} stroke={1.4} />
          </div>
        ))}
      </div>
    </PhoneScreen>
  );
}

// ────────────────────────────────────────────────────────────
function ManualInputScreen() {
  return (
    <PhoneScreen tab="record">
      <div style={{ padding: '20px 22px 22px' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 10, marginBottom: 10 }}>
          <Icon name="back" size={18} color={ML.ink} stroke={1.4} />
          <Eyebrow>Manual entry</Eyebrow>
        </div>
        <Display size={26}>食材情報を<br/>入力。</Display>
      </div>

      <Hairline />

      <div style={{ padding: '24px 22px 32px' }}>
        {/* Name */}
        <div>
          <Eyebrow>食材名</Eyebrow>
          <div style={{
            marginTop: 6, paddingBottom: 10, borderBottom: `0.5px solid ${ML.ink}`,
            fontFamily: FONT_SERIF, fontSize: 22, color: ML.ink,
          }}>卵</div>
        </div>

        {/* Quantity + Unit */}
        <div style={{ marginTop: 28, display: 'flex', gap: 28 }}>
          <div style={{ flex: 1 }}>
            <Eyebrow>数量</Eyebrow>
            <div style={{
              marginTop: 6, paddingBottom: 10, borderBottom: `0.5px solid ${ML.ink}`,
              fontFamily: FONT_SERIF, fontSize: 22, color: ML.ink,
            }}>10</div>
          </div>
          <div style={{ width: 100 }}>
            <Eyebrow>単位</Eyebrow>
            <div style={{
              marginTop: 6, paddingBottom: 10, borderBottom: `0.5px solid ${ML.hairlineStrong}`,
              fontFamily: FONT_SERIF, fontSize: 22, color: ML.ink,
              display: 'flex', justifyContent: 'space-between', alignItems: 'center',
            }}>
              <span>個</span>
              <Icon name="chev" size={14} color={ML.muted} stroke={1.4} />
            </div>
          </div>
        </div>

        {/* Location */}
        <div style={{ marginTop: 32 }}>
          <Eyebrow>保管場所</Eyebrow>
          <div style={{ display: 'flex', gap: 8, marginTop: 10 }}>
            {[
              { l: '冷蔵', en: 'Fridge', sel: true },
              { l: '冷凍', en: 'Freezer' },
              { l: '常温', en: 'Pantry' },
            ].map((p, i) => (
              <div key={i} style={{
                flex: 1, padding: '14px 8px',
                background: p.sel ? ML.ink : 'transparent',
                color: p.sel ? ML.bg : ML.ink,
                border: p.sel ? `0.5px solid ${ML.ink}` : `0.5px solid ${ML.hairlineStrong}`,
                borderRadius: 4, textAlign: 'center',
              }}>
                <div style={{ fontFamily: FONT_SERIF, fontSize: 15 }}>{p.l}</div>
                <div style={{ fontFamily: FONT_SANS, fontSize: 9, letterSpacing: 0.8, marginTop: 3, opacity: 0.7, textTransform: 'uppercase' }}>{p.en}</div>
              </div>
            ))}
          </div>
        </div>

        {/* Expiry */}
        <div style={{ marginTop: 32 }}>
          <Eyebrow>賞味期限 (任意)</Eyebrow>
          <div style={{
            marginTop: 6, paddingBottom: 10, borderBottom: `0.5px solid ${ML.hairlineStrong}`,
            fontFamily: FONT_NUM, fontSize: 18, color: ML.ink, letterSpacing: 0.5,
          }}>2026 / 05 / 23</div>
        </div>

        <div style={{ marginTop: 36 }}>
          <ButtonPrimary>在庫に追加する</ButtonPrimary>
        </div>
      </div>
    </PhoneScreen>
  );
}

Object.assign(window, { RecordScreen, ManualInputScreen });
