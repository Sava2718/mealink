// Search + Recipe detail + Steps (Editorial Calm v2)

function SearchScreen() {
  const recipes = [
    { name: '鶏ももの照り焼き', t: 25, can: true, tone: 'warm', cat: '主菜' },
    { name: 'ほうれん草のおひたし', t: 10, can: true, tone: 'sage', cat: '副菜' },
    { name: '豚バラと白菜の蒸し煮', t: 30, can: true, tone: 'sand', cat: '主菜' },
    { name: '麻婆豆腐', t: 20, can: false, miss: 2, tone: 'rose', cat: '主菜' },
    { name: '味噌汁', t: 10, can: true, tone: 'sky', cat: '汁物' },
    { name: '卵チャーハン', t: 15, can: true, tone: 'warm', cat: 'ごはん' },
    { name: 'カレーライス', t: 45, can: false, miss: 3, tone: 'sand', cat: 'ごはん' },
    { name: '焼きうどん', t: 15, can: true, tone: 'rose', cat: '麺類' },
  ];
  return (
    <PhoneScreen tab="search">
      <div style={{ padding: '20px 22px 22px' }}>
        <Eyebrow>Browse · 検索</Eyebrow>
        <Display size={28} style={{ marginTop: 8 }}>レシピを<br/>探す。</Display>

        {/* Search */}
        <div style={{
          marginTop: 22, paddingBottom: 10, borderBottom: `0.5px solid ${ML.ink}`,
          display: 'flex', alignItems: 'center', gap: 10,
        }}>
          <Icon name="search" size={16} color={ML.ink} stroke={1.4} />
          <span style={{ fontSize: 13, color: ML.muted }}>レシピを検索...</span>
        </div>
      </div>

      {/* Categories */}
      <div style={{ padding: '0 22px', display: 'flex', gap: 18, overflowX: 'auto', borderBottom: `0.5px solid ${ML.hairline}` }}>
        {[
          { l: 'すべて', a: true }, { l: '主菜' }, { l: '副菜' }, { l: '汁物' }, { l: 'ごはん' }, { l: '麺類' },
        ].map((c, i) => (
          <div key={i} style={{
            padding: '12px 0', whiteSpace: 'nowrap',
            fontSize: 13, color: c.a ? ML.ink : ML.muted,
            fontWeight: c.a ? 600 : 400,
            borderBottom: c.a ? `1.5px solid ${ML.ink}` : '1.5px solid transparent',
            marginBottom: -0.5,
          }}>{c.l}</div>
        ))}
      </div>

      {/* Filter */}
      <div style={{ padding: '14px 22px', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <Eyebrow>{recipes.length} recipes</Eyebrow>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, fontSize: 12, color: ML.sub }}>
          作れるものだけ
          <div style={{ width: 30, height: 18, borderRadius: 9, background: ML.ink, position: 'relative' }}>
            <div style={{ position: 'absolute', top: 2, right: 2, width: 14, height: 14, borderRadius: 7, background: ML.bg }} />
          </div>
        </div>
      </div>

      {/* Grid */}
      <div style={{ padding: '0 22px 32px', display: 'grid', gridTemplateColumns: '1fr 1fr', columnGap: 14, rowGap: 24 }}>
        {recipes.map((r, i) => (
          <div key={i}>
            <ImgPlaceholder h={140} radius={4} tone={r.tone} label="" />
            <div style={{ marginTop: 10 }}>
              <Eyebrow>{r.cat}</Eyebrow>
              <div style={{ fontFamily: FONT_SERIF, fontSize: 14, color: ML.ink, marginTop: 4, lineHeight: 1.35 }}>{r.name}</div>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: 6 }}>
                <span style={{ fontFamily: FONT_NUM, fontSize: 11, color: ML.sub, letterSpacing: 0.3 }}>{r.t} min</span>
                {r.can ? (
                  <span style={{ fontFamily: FONT_SANS, fontSize: 9, color: ML.sage, fontWeight: 600, letterSpacing: 1, textTransform: 'uppercase' }}>○ Ready</span>
                ) : (
                  <span style={{ fontFamily: FONT_SANS, fontSize: 9, color: ML.ochre, fontWeight: 600, letterSpacing: 1, textTransform: 'uppercase' }}>− {r.miss} items</span>
                )}
              </div>
            </div>
          </div>
        ))}
      </div>
    </PhoneScreen>
  );
}

// ────────────────────────────────────────────────────────────
function RecipeDetailScreen() {
  const ingredients = [
    { n: '鶏もも肉', en: 'Chicken thigh', q: '300', u: 'g', s: 'in' },
    { n: '玉ねぎ', en: 'Onion', q: '½', u: '個', s: 'in' },
    { n: '長ねぎ', en: 'Green onion', q: '1', u: '本', s: 'missing' },
    { n: 'にんにく', en: 'Garlic', q: '1', u: '片', s: 'in' },
    { n: '醤油', en: 'Soy sauce', q: '大さじ', u: '2', s: 'seasoning' },
    { n: 'みりん', en: 'Mirin', q: '大さじ', u: '2', s: 'seasoning' },
  ];
  return (
    <PhoneScreen bg={ML.bg}>
      {/* Hero — full bleed */}
      <div style={{ position: 'relative', marginTop: -44 }}>
        <ImgPlaceholder h={360} radius={0} tone="warm" label="鶏ももの照り焼き / hero photo" />
        {/* Overlay nav */}
        <div style={{ position: 'absolute', top: 56, left: 22, right: 22, display: 'flex', justifyContent: 'space-between' }}>
          <div style={{
            width: 36, height: 36, borderRadius: 18,
            background: 'rgba(31,26,21,0.55)', backdropFilter: 'blur(8px)',
            display: 'flex', alignItems: 'center', justifyContent: 'center',
          }}>
            <Icon name="back" size={16} color={ML.bg} stroke={1.6} />
          </div>
          <div style={{
            width: 36, height: 36, borderRadius: 18,
            background: 'rgba(31,26,21,0.55)', backdropFilter: 'blur(8px)',
            display: 'flex', alignItems: 'center', justifyContent: 'center',
          }}>
            <Icon name="heart" size={16} color={ML.bg} stroke={1.6} />
          </div>
        </div>
      </div>

      {/* Title block */}
      <div style={{ padding: '24px 22px 0' }}>
        <Eyebrow>Main · 主菜 · 02</Eyebrow>
        <Display size={32} style={{ marginTop: 10 }}>鶏ももの<br/>照り焼き。</Display>

        {/* Metrics row */}
        <div style={{ display: 'flex', gap: 0, marginTop: 24, borderTop: `0.5px solid ${ML.hairline}`, borderBottom: `0.5px solid ${ML.hairline}` }}>
          {[
            { v: '25', l: 'Minutes' },
            { v: '2', l: 'Servings' },
            { v: '450', l: 'kcal' },
          ].map((m, i, arr) => (
            <div key={i} style={{
              flex: 1, padding: '16px 0',
              borderLeft: i > 0 ? `0.5px solid ${ML.hairline}` : 'none',
            }}>
              <Metric value={m.v} label={m.l} align="center" />
            </div>
          ))}
        </div>

        {/* Status */}
        <div style={{ marginTop: 20, display: 'flex', alignItems: 'center', gap: 10 }}>
          <span style={{
            width: 8, height: 8, borderRadius: 4, background: ML.sage,
          }} />
          <Eyebrow color={ML.sage}>○ 今すぐ作れる · Ready to cook</Eyebrow>
        </div>
      </div>

      {/* Ingredients */}
      <div style={{ padding: '28px 22px 0' }}>
        <SectionHead eyebrow="Ingredients" title="材料 (2人分)" />
        <div>
          {ingredients.map((it, i, arr) => {
            const statusLabel = it.s === 'in' ? '○ 在庫あり' : it.s === 'missing' ? '✕ 不足' : '◇ 調味料';
            const statusColor = it.s === 'in' ? ML.sage : it.s === 'missing' ? ML.clay : ML.muted;
            return (
              <div key={i} style={{
                display: 'flex', alignItems: 'baseline', gap: 12,
                padding: '14px 0',
                borderBottom: i < arr.length - 1 ? `0.5px solid ${ML.hairline}` : 'none',
              }}>
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={{ fontFamily: FONT_SERIF, fontSize: 16, color: ML.ink }}>{it.n}</div>
                  <div style={{ fontFamily: FONT_SANS, fontSize: 10, color: ML.muted, letterSpacing: 0.4, marginTop: 2, textTransform: 'uppercase' }}>{it.en}</div>
                </div>
                <div style={{
                  fontFamily: FONT_NUM, fontSize: 14, color: ML.ink, fontWeight: 500,
                  minWidth: 60, textAlign: 'right',
                }}>{it.q}<span style={{ fontSize: 11, color: ML.sub, marginLeft: 4 }}>{it.u}</span></div>
                <div style={{
                  fontFamily: FONT_SANS, fontSize: 9, fontWeight: 600,
                  color: statusColor, letterSpacing: 0.6, minWidth: 64, textAlign: 'right',
                  textTransform: 'uppercase',
                }}>{statusLabel}</div>
              </div>
            );
          })}
        </div>

        {/* Missing alert */}
        <div style={{
          marginTop: 18, padding: '14px 16px',
          border: `0.5px solid ${ML.ochre}`, borderRadius: 4,
          display: 'flex', alignItems: 'center', gap: 14,
        }}>
          <Icon name="alert" size={18} color={ML.ochre} stroke={1.4} />
          <div style={{ flex: 1, minWidth: 0 }}>
            <Eyebrow color={ML.ochre}>1 missing item</Eyebrow>
            <div style={{ fontSize: 12, color: ML.ink, marginTop: 3 }}>長ねぎを買い物リストに追加</div>
          </div>
          <Icon name="chev" size={16} color={ML.ochre} stroke={1.4} />
        </div>
      </div>

      {/* CTA */}
      <div style={{ padding: '28px 22px 36px' }}>
        <ButtonPrimary>今日作る · Add to tonight</ButtonPrimary>
        <div style={{ marginTop: 12 }}>
          <ButtonGhost full>作り方を見る ↓</ButtonGhost>
        </div>
      </div>
    </PhoneScreen>
  );
}

// ────────────────────────────────────────────────────────────
function RecipeStepsScreen() {
  const steps = [
    { n: 1, title: 'Prep', text: '鶏もも肉は一口大に切り、塩こしょうを振る。' },
    { n: 2, title: 'Sear', text: 'フライパンに油をひき、中火で皮目から焼く。', active: true, tip: '皮目を下にして焼くとパリッとします' },
    { n: 3, title: 'Flip', text: '裏返してさらに2分焼き、合わせ調味料を加える。' },
    { n: 4, title: 'Finish', text: 'タレが煮詰まったら完成。お皿に盛り付ける。' },
  ];

  return (
    <PhoneScreen bg={ML.bg}>
      {/* Header */}
      <div style={{ padding: '14px 22px', display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
        <Icon name="back" size={20} color={ML.ink} stroke={1.4} />
        <Eyebrow>Step 2 of 4</Eyebrow>
        <Icon name="close" size={20} color={ML.ink} stroke={1.4} />
      </div>

      {/* Progress bar */}
      <div style={{ padding: '0 22px 24px' }}>
        <div style={{ display: 'flex', gap: 4, marginTop: 4 }}>
          {[1, 2, 3, 4].map(n => (
            <div key={n} style={{
              flex: 1, height: 2,
              background: n <= 2 ? ML.ink : ML.hairline,
            }} />
          ))}
        </div>
        <div style={{
          marginTop: 8, fontFamily: FONT_NUM, fontSize: 11,
          color: ML.sub, letterSpacing: 0.3, display: 'flex', justifyContent: 'space-between',
        }}>
          <span>02 / SEAR</span>
          <span>≈ 12 min remaining</span>
        </div>
      </div>

      <Hairline />

      {/* Active step */}
      <div style={{ padding: '24px 22px 0' }}>
        <div style={{
          fontFamily: FONT_SERIF, fontSize: 64, fontWeight: 500,
          color: ML.ink, letterSpacing: '-0.04em', lineHeight: 0.9,
        }}>02</div>
        <Display size={26} style={{ marginTop: 14 }}>Sear the<br/>chicken.</Display>

        <ImgPlaceholder h={180} radius={4} tone="warm" label="step 02 / process photo" />

        <div style={{
          marginTop: 18, fontFamily: FONT_SERIF, fontSize: 16,
          color: ML.ink, lineHeight: 1.75,
        }}>
          フライパンに油をひき、<span style={{ borderBottom: `1.5px solid ${ML.accent}`, paddingBottom: 1 }}>中火</span>で皮目から焼く。
        </div>

        <div style={{
          marginTop: 20, padding: '14px 16px',
          background: ML.surface, borderLeft: `2px solid ${ML.ink}`,
        }}>
          <Eyebrow>Tip</Eyebrow>
          <div style={{ fontSize: 13, color: ML.ink, marginTop: 4, lineHeight: 1.7 }}>
            皮目を下にしてじっくり焼くと、皮がパリッと仕上がります。
          </div>
        </div>
      </div>

      {/* Upcoming */}
      <div style={{ padding: '28px 22px 100px' }}>
        <Eyebrow>Coming up</Eyebrow>
        <div style={{ marginTop: 14 }}>
          {steps.filter(s => s.n > 2).map((s, i, arr) => (
            <div key={i} style={{
              display: 'flex', gap: 16, alignItems: 'flex-start',
              padding: '14px 0',
              borderTop: `0.5px solid ${ML.hairline}`,
              borderBottom: i === arr.length - 1 ? `0.5px solid ${ML.hairline}` : 'none',
            }}>
              <div style={{
                fontFamily: FONT_SERIF, fontSize: 18, fontWeight: 500,
                color: ML.muted, width: 22, lineHeight: 1.3,
              }}>{String(s.n).padStart(2, '0')}</div>
              <div style={{ flex: 1, minWidth: 0 }}>
                <Eyebrow>{s.title}</Eyebrow>
                <div style={{ fontFamily: FONT_SERIF, fontSize: 14, color: ML.sub, marginTop: 4, lineHeight: 1.6 }}>{s.text}</div>
              </div>
            </div>
          ))}
        </div>
      </div>

      {/* Bottom nav */}
      <div style={{
        position: 'absolute', bottom: 0, left: 0, right: 0,
        padding: '14px 22px 28px', background: ML.bg,
        borderTop: `0.5px solid ${ML.hairline}`,
        display: 'flex', gap: 10,
      }}>
        <div style={{ width: 80 }}>
          <ButtonGhost full>戻る</ButtonGhost>
        </div>
        <div style={{ flex: 1 }}>
          <ButtonPrimary>次のステップ →</ButtonPrimary>
        </div>
      </div>
    </PhoneScreen>
  );
}

Object.assign(window, { SearchScreen, RecipeDetailScreen, RecipeStepsScreen });
