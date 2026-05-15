// Auth flow + Home tab screens

function AuthScreen({ sent = false }) {
  return (
    <PhoneScreen bg="#FFF8F4">
      <div style={{ padding: '60px 28px 0', display: 'flex', flexDirection: 'column', alignItems: 'center', height: '100%' }}>
        {/* Logo */}
        <div style={{
          width: 76, height: 76, borderRadius: 22,
          background: `linear-gradient(135deg, ${ML.primary}, ${ML.primaryDark})`,
          display: 'flex', alignItems: 'center', justifyContent: 'center',
          fontSize: 38, marginBottom: 20,
          boxShadow: `0 12px 28px ${ML.primary}40`,
        }}>🍳</div>
        <div style={{ fontSize: 28, fontWeight: 800, color: ML.text, letterSpacing: 2 }}>MEALINK</div>
        <div style={{ fontSize: 13, color: ML.textLight, marginTop: 6, textAlign: 'center', lineHeight: 1.6 }}>
          冷蔵庫から、今日の献立まで。<br/>食生活、最適化。
        </div>

        {!sent ? (
          <>
            <div style={{ width: '100%', marginTop: 48 }}>
              <div style={{ fontSize: 12, fontWeight: 600, color: ML.text, marginBottom: 8 }}>メールアドレス</div>
              <div style={{
                background: ML.card, border: `1px solid ${ML.border}`,
                borderRadius: 12, padding: '14px 16px',
                fontSize: 15, color: ML.text,
              }}>you@example.com</div>
            </div>
            <button style={{
              marginTop: 16, width: '100%', padding: '15px 0',
              background: ML.primary, color: '#fff', border: 'none',
              borderRadius: 12, fontSize: 15, fontWeight: 700,
              boxShadow: `0 8px 20px ${ML.primary}50`,
            }}>ログインリンクを送る</button>
            <div style={{ fontSize: 11, color: ML.textLight, marginTop: 16, textAlign: 'center', lineHeight: 1.6 }}>
              パスワード不要・Magic Link 認証<br/>
              続行することで利用規約に同意します
            </div>
          </>
        ) : (
          <div style={{ marginTop: 48, width: '100%', textAlign: 'center' }}>
            <div style={{
              width: 64, height: 64, margin: '0 auto', borderRadius: 32,
              background: ML.successBg, color: ML.success,
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              fontSize: 30,
            }}>✓</div>
            <div style={{ fontSize: 18, fontWeight: 700, marginTop: 16 }}>メールを確認してください</div>
            <div style={{ fontSize: 13, color: ML.textLight, marginTop: 8, lineHeight: 1.7 }}>
              you@example.com に<br/>ログインリンクを送りました。
            </div>
            <div style={{
              marginTop: 24, padding: 14, background: ML.primaryLight,
              borderRadius: 10, fontSize: 12, color: ML.primaryDark, fontWeight: 600,
            }}>📬 リンクをタップでログイン</div>
          </div>
        )}
      </div>
    </PhoneScreen>
  );
}

// ────────────────────────────────────────────────────────────
// HOME — empty state
function HomeEmpty() {
  return (
    <PhoneScreen tab="home">
      <div style={{ padding: '18px 16px 24px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 24 }}>
          <div>
            <div style={{ fontSize: 13, color: ML.textLight }}>おはよう 👋</div>
            <div style={{ fontSize: 24, fontWeight: 800, marginTop: 4 }}>今日の夜ごはん</div>
          </div>
          <div style={{
            background: ML.primaryLight, color: ML.primary,
            fontSize: 12, fontWeight: 600,
            padding: '6px 12px', borderRadius: 999,
          }}>5月16日(金)</div>
        </div>

        <Card style={{ padding: 32, textAlign: 'center' }}>
          <div style={{ fontSize: 56 }}>🍽️</div>
          <div style={{ fontSize: 14, color: ML.textLight, marginTop: 12 }}>
            今日の献立がまだ決まっていません
          </div>
          <button style={{
            marginTop: 20, padding: '12px 28px',
            background: ML.primary, color: '#fff', border: 'none',
            borderRadius: 12, fontSize: 14, fontWeight: 700,
            boxShadow: `0 6px 16px ${ML.primary}40`,
          }}>献立を探す</button>
        </Card>

        <div style={{ marginTop: 24 }}>
          <Section title="今ある食材で作れる" action="もっと見る">
            <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
              {[
                { name: '鶏ももの照り焼き', time: 25, tone: 'warm' },
                { name: '豚バラと白菜の蒸し煮', time: 30, tone: 'green' },
                { name: '卵とトマトの炒め物', time: 15, tone: 'sand' },
              ].map((r, i) => (
                <Card key={i} pad={10} style={{ display: 'flex', gap: 12, alignItems: 'center' }}>
                  <ImgPlaceholder w={64} h={64} radius={10} tone={r.tone} label="" />
                  <div style={{ flex: 1 }}>
                    <div style={{ fontSize: 14, fontWeight: 600 }}>{r.name}</div>
                    <div style={{ fontSize: 11, color: ML.textLight, marginTop: 4, display: 'flex', gap: 10 }}>
                      <span>⏱ {r.time}分</span>
                      <span style={{ color: ML.success, fontWeight: 600 }}>✓ 作れる</span>
                    </div>
                  </div>
                  <div style={{
                    width: 28, height: 28, borderRadius: 14,
                    background: ML.primary, color: '#fff',
                    display: 'flex', alignItems: 'center', justifyContent: 'center',
                    fontSize: 16, fontWeight: 400,
                  }}>+</div>
                </Card>
              ))}
            </div>
          </Section>
        </div>

        <div style={{ marginTop: 20 }}>
          <Card style={{ background: '#FFF7E6', border: `1px solid #FFE0B2`, display: 'flex', gap: 12, alignItems: 'center' }}>
            <div style={{ fontSize: 26 }}>⚠️</div>
            <div style={{ flex: 1 }}>
              <div style={{ fontSize: 13, fontWeight: 700, color: '#D84315' }}>賞味期限が近い食材</div>
              <div style={{ fontSize: 11, color: '#6D4C41', marginTop: 2 }}>牛乳があと2日で期限切れです</div>
            </div>
            <button style={{
              padding: '6px 12px', background: '#F57C00', color: '#fff',
              border: 'none', borderRadius: 8, fontSize: 11, fontWeight: 700,
            }}>確認</button>
          </Card>
        </div>
      </div>
    </PhoneScreen>
  );
}

// HOME — with planned menu
function HomePlanned() {
  return (
    <PhoneScreen tab="home">
      <div style={{ padding: '18px 16px 24px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 20 }}>
          <div>
            <div style={{ fontSize: 13, color: ML.textLight }}>おはよう 👋</div>
            <div style={{ fontSize: 24, fontWeight: 800, marginTop: 4 }}>今日の夜ごはん</div>
          </div>
          <div style={{
            background: ML.primaryLight, color: ML.primary,
            fontSize: 12, fontWeight: 600,
            padding: '6px 12px', borderRadius: 999,
          }}>5月16日(金)</div>
        </div>

        {/* Main menu card */}
        <Card pad={14}>
          <ImgPlaceholder h={150} tone="warm" label="鶏ももの照り焼き" />
          <div style={{ marginTop: 12 }}>
            <div style={{ fontSize: 18, fontWeight: 700 }}>鶏ももの照り焼き</div>
            <div style={{ display: 'flex', gap: 14, marginTop: 8, fontSize: 12, color: ML.textLight, alignItems: 'center' }}>
              <span>⏱ 25分</span>
              <span>👥 2人分</span>
              <span style={{
                background: ML.successBg, color: ML.success,
                padding: '3px 10px', borderRadius: 999, fontWeight: 700, fontSize: 11,
              }}>✓ 作れる</span>
            </div>
            <button style={{
              marginTop: 12, width: '100%', padding: '10px 0',
              background: '#E8F5E9', color: ML.success, border: 'none',
              borderRadius: 10, fontSize: 13, fontWeight: 700,
            }}>✓ 記録する</button>
          </div>
        </Card>

        <div style={{ display: 'flex', gap: 8, marginTop: 8 }}>
          <button style={{ flex: 1, padding: '10px 0', background: 'transparent', border: `1px solid ${ML.border}`, borderRadius: 10, fontSize: 13, fontWeight: 600, color: ML.text }}>変更</button>
          <button style={{ flex: 1, padding: '10px 0', background: 'transparent', border: `1px solid ${ML.danger}`, borderRadius: 10, fontSize: 13, fontWeight: 600, color: ML.danger }}>削除</button>
        </div>

        {/* Second dish */}
        <Card pad={10} style={{ marginTop: 12, display: 'flex', gap: 12, alignItems: 'center' }}>
          <ImgPlaceholder w={70} h={70} radius={10} tone="green" label="" />
          <div style={{ flex: 1 }}>
            <div style={{ fontSize: 14, fontWeight: 600 }}>ほうれん草のおひたし</div>
            <div style={{ fontSize: 11, color: ML.textLight, marginTop: 4 }}>⏱ 10分 · 副菜</div>
          </div>
          <div style={{ fontSize: 18, color: ML.textLight }}>›</div>
        </Card>

        {/* Add another */}
        <div style={{
          marginTop: 10, padding: 14, textAlign: 'center',
          border: `2px dashed ${ML.border}`, borderRadius: 12,
          color: ML.textLight, fontSize: 13, fontWeight: 600,
        }}>+ もう一品追加する</div>

        {/* Nutrition preview */}
        <div style={{ marginTop: 20 }}>
          <Section title="この献立の栄養">
            <Card>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 12 }}>
                <div style={{ fontSize: 11, color: ML.textLight }}>本日推定スコア</div>
                <div style={{ fontSize: 13, fontWeight: 700, color: ML.success }}>72点</div>
              </div>
              {[
                ['タンパク質', 0.8, ML.success],
                ['脂質', 0.55, ML.warning],
                ['炭水化物', 0.7, ML.success],
                ['食物繊維', 0.35, ML.danger],
              ].map(([n, v, c], i) => (
                <div key={i} style={{ marginBottom: 8 }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: 11, marginBottom: 3 }}>
                    <span>{n}</span><span style={{ fontWeight: 600 }}>{Math.round(v*100)}%</span>
                  </div>
                  <div style={{ height: 6, background: ML.border, borderRadius: 3, overflow: 'hidden' }}>
                    <div style={{ width: `${v*100}%`, height: '100%', background: c, borderRadius: 3 }} />
                  </div>
                </div>
              ))}
            </Card>
          </Section>
        </div>
      </div>
    </PhoneScreen>
  );
}

// ────────────────────────────────────────────────────────────
// Add Recipe — full screen sheet
function AddRecipeScreen() {
  const recipes = [
    { name: '鶏ももの照り焼き', t: 25, can: true, tone: 'warm' },
    { name: '豚バラ白菜', t: 30, can: true, tone: 'green' },
    { name: '麻婆豆腐', t: 20, can: false, miss: 2, tone: 'sand' },
    { name: '卵チャーハン', t: 15, can: true, tone: 'sky' },
    { name: 'カレーライス', t: 45, can: false, miss: 3, tone: 'warm' },
    { name: '味噌汁', t: 10, can: true, tone: 'mint' },
  ];
  return (
    <PhoneScreen bg={ML.bg}>
      {/* Sheet header */}
      <div style={{ padding: '8px 16px 12px', display: 'flex', alignItems: 'center', gap: 12 }}>
        <div style={{ fontSize: 22, color: ML.text }}>‹</div>
        <div style={{ fontSize: 17, fontWeight: 700, flex: 1, textAlign: 'center', marginRight: 22 }}>レシピを選ぶ</div>
      </div>

      <div style={{ padding: '0 16px 24px' }}>
        {/* Search */}
        <div style={{
          background: ML.card, borderRadius: 12, padding: '12px 16px',
          display: 'flex', gap: 10, alignItems: 'center',
          border: `1px solid ${ML.border}`,
        }}>
          <span style={{ color: ML.textLight }}>🔍</span>
          <span style={{ color: ML.textLight, fontSize: 14 }}>レシピ検索...</span>
        </div>

        {/* Category chips */}
        <div style={{ display: 'flex', gap: 8, marginTop: 14, overflowX: 'auto' }}>
          {['すべて', '主菜', '副菜', '汁物', 'ごはん', '麺類'].map((c, i) => (
            <Chip key={i} active={i === 0}>{c}</Chip>
          ))}
        </div>

        {/* Filter bar */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: 14, marginBottom: 12 }}>
          <span style={{ fontSize: 12, color: ML.textLight }}>{recipes.length}件</span>
          <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
            <span style={{ fontSize: 12, color: ML.textLight }}>作れるものだけ</span>
            <div style={{
              width: 36, height: 22, borderRadius: 11,
              background: ML.border, position: 'relative',
            }}>
              <div style={{ position: 'absolute', top: 2, left: 2, width: 18, height: 18, borderRadius: 9, background: '#fff', boxShadow: '0 1px 2px rgba(0,0,0,0.2)' }} />
            </div>
          </div>
        </div>

        {/* Grid */}
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10 }}>
          {recipes.map((r, i) => (
            <Card key={i} pad={8}>
              <ImgPlaceholder h={90} radius={8} tone={r.tone} label="" />
              <div style={{ fontSize: 13, fontWeight: 600, marginTop: 8 }}>{r.name}</div>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: 4 }}>
                <span style={{ fontSize: 11, color: ML.textLight }}>⏱ {r.t}分</span>
                {r.can ? (
                  <span style={{ fontSize: 10, fontWeight: 700, color: ML.success, background: ML.successBg, padding: '2px 6px', borderRadius: 6 }}>✓</span>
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

Object.assign(window, { AuthScreen, HomeEmpty, HomePlanned, AddRecipeScreen });
