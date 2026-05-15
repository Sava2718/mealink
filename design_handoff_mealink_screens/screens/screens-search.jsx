// Search tab + Recipe detail + Recipe steps

function SearchScreen() {
  const recipes = [
    { name: '鶏ももの照り焼き', t: 25, can: true, tone: 'warm' },
    { name: 'ほうれん草のおひたし', t: 10, can: true, tone: 'green' },
    { name: '豚バラと白菜の蒸し煮', t: 30, can: true, tone: 'sand' },
    { name: '麻婆豆腐', t: 20, can: false, miss: 2, tone: 'warm' },
    { name: '味噌汁', t: 10, can: true, tone: 'mint' },
    { name: '卵チャーハン', t: 15, can: true, tone: 'sky' },
    { name: 'カレーライス', t: 45, can: false, miss: 3, tone: 'warm' },
    { name: '焼きうどん', t: 15, can: true, tone: 'sand' },
  ];
  return (
    <PhoneScreen tab="search">
      <div style={{ padding: '20px 16px 24px' }}>
        {/* Search */}
        <div style={{
          background: ML.card, borderRadius: 12, padding: '12px 16px',
          display: 'flex', gap: 10, alignItems: 'center',
          boxShadow: '0 1px 3px rgba(0,0,0,0.04)',
        }}>
          <span style={{ color: ML.textLight }}>🔍</span>
          <span style={{ color: ML.textLight, fontSize: 14 }}>レシピ検索...</span>
        </div>

        <div style={{ display: 'flex', gap: 8, marginTop: 14, overflowX: 'auto' }}>
          {['すべて', '主菜', '副菜', '汁物', 'ごはん', '麺類'].map((c, i) => (
            <Chip key={i} active={i === 0}>{c}</Chip>
          ))}
        </div>

        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: 14, marginBottom: 12 }}>
          <span style={{ fontSize: 12, color: ML.textLight }}>{recipes.length}件</span>
          <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
            <span style={{ fontSize: 12, color: ML.textLight }}>作れるものだけ</span>
            <div style={{ width: 36, height: 22, borderRadius: 11, background: ML.primary, position: 'relative' }}>
              <div style={{ position: 'absolute', top: 2, right: 2, width: 18, height: 18, borderRadius: 9, background: '#fff', boxShadow: '0 1px 2px rgba(0,0,0,0.2)' }} />
            </div>
          </div>
        </div>

        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10 }}>
          {recipes.map((r, i) => (
            <Card key={i} pad={8}>
              <ImgPlaceholder h={100} radius={8} tone={r.tone} label="" />
              <div style={{ fontSize: 13, fontWeight: 600, marginTop: 8 }}>{r.name}</div>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: 4 }}>
                <span style={{ fontSize: 11, color: ML.textLight }}>⏱ {r.t}分</span>
                {r.can ? (
                  <span style={{ fontSize: 10, fontWeight: 700, color: ML.success, background: ML.successBg, padding: '2px 6px', borderRadius: 6 }}>✓ 作れる</span>
                ) : (
                  <span style={{ fontSize: 10, fontWeight: 700, color: '#F57C00', background: '#FFE0B2', padding: '2px 6px', borderRadius: 6 }}>不足{r.miss}</span>
                )}
              </div>
            </Card>
          ))}
        </div>
      </div>
    </PhoneScreen>
  );
}

// ────────────────────────────────────────────────────────────
function RecipeDetailScreen() {
  const ingredients = [
    { e: '🍗', n: '鶏もも肉', q: '300g', s: 'in' },
    { e: '🧅', n: '玉ねぎ', q: '1/2個', s: 'in' },
    { e: '🥬', n: '長ねぎ', q: '1本', s: 'missing' },
    { e: '🧄', n: 'にんにく', q: '1片', s: 'in' },
    { e: '🍶', n: '醤油', q: '大さじ2', s: 'seasoning' },
    { e: '🍯', n: 'みりん', q: '大さじ2', s: 'seasoning' },
  ];
  const statusStyles = {
    in: { bg: '#E8F5E9', border: '#C8E6C9', color: ML.success, label: '✓ 在庫' },
    missing: { bg: '#FFEBEE', border: '#FFCDD2', color: ML.danger, label: '✗ 不足' },
    seasoning: { bg: '#F5F5F5', border: '#E0E0E0', color: '#9E9E9E', label: '調味料' },
  };
  return (
    <PhoneScreen bg="#F5F5F5">
      {/* Hero */}
      <div style={{ position: 'relative', marginTop: -44 }}>
        <ImgPlaceholder h={280} radius={0} tone="warm" label="鶏ももの照り焼き" />
        <div style={{ position: 'absolute', top: 56, left: 16, right: 16, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <div style={{
            width: 40, height: 40, borderRadius: 20, background: 'rgba(0,0,0,0.35)',
            color: '#fff', display: 'flex', alignItems: 'center', justifyContent: 'center',
            fontSize: 20,
          }}>‹</div>
          <div style={{
            background: ML.success, color: '#fff',
            padding: '8px 14px', borderRadius: 20,
            fontSize: 12, fontWeight: 700,
            boxShadow: '0 4px 12px rgba(0,0,0,0.15)',
          }}>✓ 今すぐ作れる</div>
        </div>
      </div>

      {/* Header card */}
      <div style={{
        background: '#fff', borderRadius: '24px 24px 0 0',
        marginTop: -20, padding: 22, position: 'relative',
      }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', gap: 12 }}>
          <div style={{ fontSize: 22, fontWeight: 800, lineHeight: 1.3 }}>鶏ももの<br/>照り焼き</div>
          <div style={{ fontSize: 24, color: '#E0E0E0' }}>♡</div>
        </div>

        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8, marginTop: 14 }}>
          {[['⏱', '25分'], ['👥', '2人分'], ['🔥', '450kcal'], ['🍚', '主菜']].map(([i, l], idx) => (
            <div key={idx} style={{
              padding: '6px 10px', background: '#F5F5F5', borderRadius: 8,
              fontSize: 12, fontWeight: 500, color: '#5D4037',
            }}>{i} {l}</div>
          ))}
        </div>

        <div style={{ display: 'flex', gap: 10, marginTop: 16 }}>
          <button style={{
            flex: 1, padding: 14, background: ML.success, color: '#fff',
            border: 'none', borderRadius: 12, fontSize: 15, fontWeight: 700,
            boxShadow: `0 6px 16px ${ML.success}40`,
          }}>🍳 今日作る</button>
          <button style={{
            flex: 1, padding: 14, background: '#fff', color: ML.success,
            border: `2px solid ${ML.success}`, borderRadius: 12, fontSize: 15, fontWeight: 700,
          }}>📅 献立に追加</button>
        </div>
      </div>

      {/* Ingredients */}
      <div style={{ padding: '8px 16px 0' }}>
        <Card style={{ marginTop: 8 }} pad={20}>
          <div style={{ display: 'flex', alignItems: 'baseline', gap: 8 }}>
            <div style={{ fontSize: 18, fontWeight: 800 }}>材料</div>
            <div style={{ fontSize: 13, color: ML.textLight }}>(2人分)</div>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, marginTop: 12 }}>
            {ingredients.map((it, i) => {
              const s = statusStyles[it.s];
              return (
                <div key={i} style={{
                  display: 'flex', gap: 12, alignItems: 'center',
                  padding: 12, background: s.bg, border: `1px solid ${s.border}`,
                  borderRadius: 10,
                }}>
                  <div style={{
                    width: 38, height: 38, borderRadius: 8, background: '#F5F5F5',
                    display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 22,
                  }}>{it.e}</div>
                  <div style={{ flex: 1 }}>
                    <div style={{ fontSize: 14, fontWeight: 600 }}>{it.n}</div>
                    <div style={{ fontSize: 11, color: '#7F8C8D' }}>{it.q}</div>
                  </div>
                  <div style={{
                    padding: '4px 8px', borderRadius: 6,
                    background: s.color, color: '#fff', fontSize: 10, fontWeight: 700,
                  }}>{s.label}</div>
                </div>
              );
            })}
          </div>

          {/* Missing alert */}
          <div style={{
            marginTop: 14, padding: 14,
            background: '#FFE0B2', border: '1px solid #FFB74D',
            borderRadius: 12, display: 'flex', gap: 10, alignItems: 'center',
          }}>
            <div style={{ fontSize: 20 }}>⚠️</div>
            <div style={{ flex: 1, minWidth: 0 }}>
              <div style={{ fontSize: 12, fontWeight: 700, color: '#D84315' }}>1品の材料が不足しています</div>
              <div style={{ fontSize: 10, color: '#6D4C41', marginTop: 2 }}>買い物リストに追加して購入しましょう</div>
            </div>
            <button style={{ padding: '6px 10px', background: '#F57C00', color: '#fff', border: 'none', borderRadius: 7, fontSize: 11, fontWeight: 700 }}>🛒 リスト</button>
          </div>
        </Card>
      </div>

      <div style={{ padding: 16 }}>
        <button style={{
          width: '100%', padding: 14, background: ML.primary, color: '#fff',
          border: 'none', borderRadius: 12, fontSize: 14, fontWeight: 700,
        }}>作り方を見る →</button>
      </div>
    </PhoneScreen>
  );
}

// ────────────────────────────────────────────────────────────
function RecipeStepsScreen() {
  const steps = [
    { n: 1, text: '鶏もも肉は一口大に切り、塩こしょうを振る。', tip: '皮目を下にして焼くとパリッとします' },
    { n: 2, text: 'フライパンに油をひき、中火で皮目から焼く。' },
    { n: 3, text: '裏返してさらに2分焼き、合わせ調味料を加える。' },
    { n: 4, text: 'タレが煮詰まったら完成。お皿に盛り付ける。' },
  ];
  return (
    <PhoneScreen bg="#F5F5F5">
      {/* Header */}
      <div style={{ padding: '8px 16px 4px', display: 'flex', alignItems: 'center', gap: 12 }}>
        <div style={{ fontSize: 22 }}>‹</div>
        <div style={{ flex: 1, fontSize: 16, fontWeight: 700, textAlign: 'center', marginRight: 22 }}>作り方</div>
      </div>

      <div style={{ padding: '8px 16px' }}>
        {/* Progress */}
        <Card pad={14}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <div style={{ fontSize: 13, fontWeight: 600 }}>ステップ 2 / 4</div>
            <div style={{ fontSize: 11, color: ML.textLight }}>残り 約12分</div>
          </div>
          <div style={{ height: 6, background: ML.border, borderRadius: 3, marginTop: 8, overflow: 'hidden' }}>
            <div style={{ width: '50%', height: '100%', background: ML.primary, borderRadius: 3 }} />
          </div>
        </Card>

        {/* Active step */}
        <Card style={{ marginTop: 12, border: `2px solid ${ML.primary}` }} pad={18}>
          <div style={{ display: 'flex', gap: 12, alignItems: 'center' }}>
            <div style={{
              width: 36, height: 36, borderRadius: 18, background: ML.primary,
              color: '#fff', display: 'flex', alignItems: 'center', justifyContent: 'center',
              fontSize: 16, fontWeight: 700,
            }}>2</div>
            <div style={{ fontSize: 13, fontWeight: 700, color: ML.primary }}>進行中</div>
          </div>
          <ImgPlaceholder h={140} radius={12} tone="warm" label="step illustration" />
          <div style={{ fontSize: 15, lineHeight: 1.6, marginTop: 12 }}>
            フライパンに油をひき、<b>中火</b>で皮目から焼く。
          </div>
          <div style={{
            marginTop: 10, padding: 10, background: ML.primaryLight,
            borderRadius: 8, fontSize: 11, color: ML.primaryDark, fontWeight: 600,
          }}>💡 皮目を下にして焼くとパリッとします</div>
        </Card>

        {/* Next steps preview */}
        <div style={{ marginTop: 16, fontSize: 13, fontWeight: 700, color: ML.textLight }}>このあと</div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8, marginTop: 8 }}>
          {steps.slice(2).map((s, i) => (
            <Card key={i} pad={12} style={{ display: 'flex', gap: 10, alignItems: 'center' }}>
              <div style={{
                width: 28, height: 28, borderRadius: 14, background: ML.bg,
                color: ML.textLight, display: 'flex', alignItems: 'center', justifyContent: 'center',
                fontSize: 12, fontWeight: 700,
              }}>{s.n}</div>
              <div style={{ flex: 1, fontSize: 12, color: ML.textLight, lineHeight: 1.5 }}>{s.text}</div>
            </Card>
          ))}
        </div>
      </div>

      {/* Bottom nav */}
      <div style={{
        position: 'absolute', bottom: 0, left: 0, right: 0,
        padding: '14px 16px 28px', background: '#fff',
        borderTop: `1px solid ${ML.border}`,
        display: 'flex', gap: 10,
      }}>
        <button style={{
          padding: '12px 18px', background: ML.bg, border: `1px solid ${ML.border}`,
          borderRadius: 10, fontSize: 13, fontWeight: 600,
        }}>‹ 戻る</button>
        <button style={{
          flex: 1, padding: '12px 0', background: ML.primary, color: '#fff',
          border: 'none', borderRadius: 10, fontSize: 14, fontWeight: 700,
        }}>次のステップ →</button>
      </div>
    </PhoneScreen>
  );
}

Object.assign(window, { SearchScreen, RecipeDetailScreen, RecipeStepsScreen });
