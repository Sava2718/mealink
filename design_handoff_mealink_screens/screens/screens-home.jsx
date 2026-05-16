// Auth + Home (Editorial Calm v2)

function AuthScreen({ sent = false }) {
  return (
    <PhoneScreen bg={ML.bg}>
      <div style={{ padding: '60px 32px 0', height: '100%', display: 'flex', flexDirection: 'column' }}>
        {/* Wordmark — no logo, type-driven */}
        <div>
          <Eyebrow>Magic Link</Eyebrow>
          <div style={{
            fontFamily: FONT_SERIF, fontSize: 44, fontWeight: 500,
            letterSpacing: '0.04em', color: ML.ink, marginTop: 12, lineHeight: 1,
          }}>MEALINK</div>
          <div style={{ marginTop: 10, fontSize: 12, color: ML.sub, lineHeight: 1.8, fontFamily: FONT_SERIF }}>
            冷蔵庫から、今日の献立まで。<br/>
            食生活を、もう少しだけ丁寧に。
          </div>
        </div>

        <div style={{ flex: 1 }} />

        {!sent ? (
          <div style={{ marginBottom: 60 }}>
            <Eyebrow>Email address</Eyebrow>
            <div style={{
              marginTop: 8, borderBottom: `0.5px solid ${ML.ink}`,
              padding: '10px 0', fontSize: 16, color: ML.ink, fontFamily: FONT_SANS,
            }}>you@example.com</div>
            <div style={{ marginTop: 28 }}>
              <ButtonPrimary>ログインリンクを送る</ButtonPrimary>
            </div>
            <div style={{ marginTop: 16, fontSize: 11, color: ML.muted, lineHeight: 1.7, fontFamily: FONT_SANS }}>
              パスワード不要 · Magic Link 認証<br/>
              続行することで利用規約に同意します
            </div>
          </div>
        ) : (
          <div style={{ marginBottom: 60 }}>
            <Eyebrow>Sent</Eyebrow>
            <Display size={26} style={{ marginTop: 8 }}>メールを確認してください</Display>
            <div style={{ marginTop: 12, fontSize: 13, color: ML.sub, lineHeight: 1.8, fontFamily: FONT_SERIF }}>
              you@example.com に<br/>
              ログインリンクを送りました。
            </div>
            <div style={{
              marginTop: 28, padding: '16px 18px',
              border: `0.5px solid ${ML.ink}`, borderRadius: 4,
              fontSize: 12, color: ML.ink, fontFamily: FONT_SANS,
              letterSpacing: 0.5,
            }}>↗ メール内のリンクをタップ</div>
          </div>
        )}
      </div>
    </PhoneScreen>
  );
}

// ────────────────────────────────────────────────────────────
function HomeHeader() {
  return (
    <div style={{ padding: '20px 22px 20px' }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
        <div>
          <Eyebrow>5月16日 (金)</Eyebrow>
          <Display size={28} style={{ marginTop: 8 }}>今日の<br/>夜ごはん。</Display>
        </div>
        <div style={{
          fontFamily: FONT_SERIF, fontSize: 32, fontWeight: 500,
          color: ML.ink, opacity: 0.3, letterSpacing: '-0.02em',
        }}>16</div>
      </div>
    </div>
  );
}

function HomeEmpty() {
  return (
    <PhoneScreen tab="home">
      <HomeHeader />
      <Hairline />

      <div style={{ padding: '40px 22px 36px', textAlign: 'center' }}>
        <Eyebrow>Tonight's plan</Eyebrow>
        <div style={{
          fontFamily: FONT_SERIF, fontSize: 18, color: ML.sub,
          marginTop: 14, lineHeight: 1.7,
        }}>まだ決まっていません</div>
        <div style={{ marginTop: 22 }}>
          <ButtonPrimary full={false}>献立を探す</ButtonPrimary>
        </div>
      </div>

      <Hairline />

      {/* Suggestions */}
      <div style={{ padding: '24px 22px 0' }}>
        <SectionHead eyebrow="From your fridge" title="今ある食材で作れる" action="View all" />
        <div>
          {[
            { name: '鶏ももの照り焼き', time: 25, tone: 'warm', cat: '主菜' },
            { name: '豚バラと白菜の蒸し煮', time: 30, tone: 'sage', cat: '主菜' },
            { name: '卵とトマトの炒め物', time: 15, tone: 'rose', cat: '副菜' },
          ].map((r, i, arr) => (
            <div key={i}>
              <div style={{ display: 'flex', gap: 16, alignItems: 'center', padding: '14px 0' }}>
                <ImgPlaceholder w={72} h={72} radius={4} tone={r.tone} label="" />
                <div style={{ flex: 1, minWidth: 0 }}>
                  <Eyebrow>{r.cat}</Eyebrow>
                  <div style={{ fontFamily: FONT_SERIF, fontSize: 16, color: ML.ink, marginTop: 4 }}>{r.name}</div>
                  <div style={{ display: 'flex', gap: 14, marginTop: 6, fontSize: 11, color: ML.sub, fontFamily: FONT_NUM, letterSpacing: 0.3 }}>
                    <span>{r.time} min</span>
                    <span>·</span>
                    <span style={{ color: ML.sage }}>○ 作れる</span>
                  </div>
                </div>
                <Icon name="plus" size={20} color={ML.ink} stroke={1.4} />
              </div>
              {i < arr.length - 1 && <Hairline />}
            </div>
          ))}
        </div>
      </div>

      {/* Alert */}
      <div style={{ padding: '28px 22px 32px' }}>
        <div style={{
          border: `0.5px solid ${ML.ochre}`, padding: '14px 16px', borderRadius: 4,
          display: 'flex', gap: 14, alignItems: 'center',
        }}>
          <Icon name="alert" size={18} color={ML.ochre} stroke={1.4} />
          <div style={{ flex: 1, minWidth: 0 }}>
            <Eyebrow color={ML.ochre}>2 days left</Eyebrow>
            <div style={{ fontSize: 13, color: ML.ink, marginTop: 3, fontFamily: FONT_SANS }}>牛乳の賞味期限が近づいています</div>
          </div>
          <Icon name="chev" size={16} color={ML.ochre} stroke={1.4} />
        </div>
      </div>
    </PhoneScreen>
  );
}

// HOME — planned
function HomePlanned() {
  return (
    <PhoneScreen tab="home">
      <HomeHeader />
      <Hairline />

      {/* Main dish — editorial */}
      <div style={{ padding: '22px 22px 0' }}>
        <Eyebrow>Main · 主菜</Eyebrow>
        <div style={{ marginTop: 10 }}>
          <ImgPlaceholder h={200} radius={4} tone="warm" label="鶏ももの照り焼き / photo" />
        </div>
        <div style={{ marginTop: 14 }}>
          <Display size={22}>鶏ももの<br/>照り焼き</Display>
          <div style={{
            display: 'flex', gap: 18, marginTop: 12,
            fontFamily: FONT_NUM, fontSize: 12, color: ML.sub, letterSpacing: 0.3,
          }}>
            <span>25 min</span>
            <span style={{ color: ML.hairlineStrong }}>|</span>
            <span>2 servings</span>
            <span style={{ color: ML.hairlineStrong }}>|</span>
            <span style={{ color: ML.sage, fontWeight: 600 }}>○ READY</span>
          </div>
        </div>
        <div style={{ marginTop: 18 }}>
          <ButtonPrimary>食べたことを記録する</ButtonPrimary>
        </div>
      </div>

      {/* Side dish — swipe-revealed state */}
      <div style={{ padding: '32px 22px 0' }}>
        <Eyebrow>Side · 副菜</Eyebrow>
      </div>
      <div style={{ position: 'relative', height: 88, margin: '12px 0 0' }}>
        {/* underlying delete */}
        <div style={{
          position: 'absolute', inset: '0 0 0 0',
          background: ML.clay, display: 'flex', justifyContent: 'flex-end', alignItems: 'center',
          paddingRight: 32,
        }}>
          <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', color: ML.bg, gap: 4 }}>
            <Icon name="trash" size={18} color={ML.bg} stroke={1.4} />
            <span style={{ fontSize: 10, fontWeight: 600, letterSpacing: 1, textTransform: 'uppercase' }}>削除</span>
          </div>
        </div>
        {/* card on top */}
        <div style={{
          position: 'absolute', inset: 0, background: ML.bg,
          padding: '14px 22px', display: 'flex', gap: 14, alignItems: 'center',
          transform: 'translateX(-80px)', borderTop: `0.5px solid ${ML.hairline}`, borderBottom: `0.5px solid ${ML.hairline}`,
        }}>
          <ImgPlaceholder w={60} h={60} radius={4} tone="sage" label="" />
          <div style={{ flex: 1, minWidth: 0 }}>
            <div style={{ fontFamily: FONT_SERIF, fontSize: 15, color: ML.ink }}>ほうれん草のおひたし</div>
            <div style={{ fontFamily: FONT_NUM, fontSize: 11, color: ML.sub, marginTop: 4, letterSpacing: 0.3 }}>10 min · 副菜</div>
          </div>
          <Icon name="chev" size={16} color={ML.muted} stroke={1.4} />
        </div>
      </div>

      {/* Add another */}
      <div style={{ padding: '24px 22px 0' }}>
        <div style={{
          padding: '16px 0', borderTop: `0.5px dashed ${ML.hairlineStrong}`,
          borderBottom: `0.5px dashed ${ML.hairlineStrong}`,
          textAlign: 'center', fontSize: 12, color: ML.sub,
          fontFamily: FONT_SANS, letterSpacing: 0.5,
          display: 'flex', justifyContent: 'center', alignItems: 'center', gap: 8,
        }}>
          <Icon name="plus" size={14} color={ML.sub} stroke={1.4} />
          もう一品追加する
        </div>
      </div>

      {/* Nutrition summary */}
      <div style={{ padding: '32px 22px 36px' }}>
        <SectionHead eyebrow="Nutrition" title="この献立の栄養" />
        <div style={{ display: 'flex', alignItems: 'baseline', gap: 16, marginBottom: 18 }}>
          <Metric value="72" label="Score / 100" />
          <div style={{ flex: 1 }} />
          <Eyebrow color={ML.sage}>○ Balanced</Eyebrow>
        </div>
        {[
          ['Protein', 0.80, 'タンパク質'],
          ['Fat', 0.55, '脂質'],
          ['Carbs', 0.70, '炭水化物'],
          ['Fiber', 0.35, '食物繊維'],
        ].map(([en, v, jp], i) => (
          <div key={i} style={{ marginBottom: 12 }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', marginBottom: 5 }}>
              <div style={{ display: 'flex', gap: 8, alignItems: 'baseline' }}>
                <span style={{ fontFamily: FONT_SANS, fontSize: 11, letterSpacing: 0.8, textTransform: 'uppercase', color: ML.muted, fontWeight: 600 }}>{en}</span>
                <span style={{ fontFamily: FONT_SERIF, fontSize: 13, color: ML.ink }}>{jp}</span>
              </div>
              <span style={{ fontFamily: FONT_NUM, fontSize: 12, color: ML.ink, fontWeight: 500 }}>{Math.round(v*100)}%</span>
            </div>
            <div style={{ height: 1, background: ML.hairline, position: 'relative' }}>
              <div style={{ position: 'absolute', left: 0, top: -0.5, height: 2, width: `${v*100}%`, background: ML.ink }} />
            </div>
          </div>
        ))}
      </div>
    </PhoneScreen>
  );
}

// ────────────────────────────────────────────────────────────
// Add Recipe — sheet
function AddRecipeScreen() {
  const recipes = [
    { name: '鶏ももの照り焼き', t: 25, can: true, tone: 'warm', cat: '主菜' },
    { name: '豚バラ白菜', t: 30, can: true, tone: 'sage', cat: '主菜' },
    { name: '麻婆豆腐', t: 20, can: false, miss: 2, tone: 'rose', cat: '主菜' },
    { name: '卵チャーハン', t: 15, can: true, tone: 'sky', cat: 'ごはん' },
    { name: 'カレーライス', t: 45, can: false, miss: 3, tone: 'warm', cat: 'ごはん' },
    { name: '味噌汁', t: 10, can: true, tone: 'sand', cat: '汁物' },
  ];
  return (
    <PhoneScreen bg={ML.bg}>
      {/* Sheet header */}
      <div style={{ padding: '10px 22px 16px', display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
        <Icon name="close" size={20} color={ML.ink} stroke={1.4} />
        <Eyebrow>Browse · 12 recipes</Eyebrow>
        <div style={{ width: 20 }} />
      </div>

      <Hairline />

      <div style={{ padding: '20px 22px 0' }}>
        <Display size={26}>レシピを<br/>選ぶ。</Display>

        {/* Search underline */}
        <div style={{
          marginTop: 22, paddingBottom: 10, borderBottom: `0.5px solid ${ML.ink}`,
          display: 'flex', alignItems: 'center', gap: 10,
        }}>
          <Icon name="search" size={16} color={ML.ink} stroke={1.4} />
          <span style={{ fontSize: 13, color: ML.muted }}>レシピを検索...</span>
        </div>

        {/* Categories — text only, underlined for active */}
        <div style={{ display: 'flex', gap: 18, marginTop: 20, overflowX: 'auto', paddingBottom: 4 }}>
          {[
            { l: 'すべて', a: true },
            { l: '主菜' }, { l: '副菜' }, { l: '汁物' }, { l: 'ごはん' }, { l: '麺類' },
          ].map((c, i) => (
            <div key={i} style={{
              fontSize: 13, color: c.a ? ML.ink : ML.muted,
              fontWeight: c.a ? 600 : 400,
              paddingBottom: 4,
              borderBottom: c.a ? `1.5px solid ${ML.ink}` : '1.5px solid transparent',
              whiteSpace: 'nowrap',
            }}>{c.l}</div>
          ))}
        </div>

        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: 18, marginBottom: 16 }}>
          <Eyebrow>{recipes.length} results</Eyebrow>
          <div style={{ display: 'flex', alignItems: 'center', gap: 8, fontSize: 12, color: ML.sub }}>
            作れるものだけ
            <div style={{ width: 30, height: 18, borderRadius: 9, background: ML.muted, position: 'relative' }}>
              <div style={{ position: 'absolute', top: 2, left: 2, width: 14, height: 14, borderRadius: 7, background: ML.bg }} />
            </div>
          </div>
        </div>
      </div>

      {/* Grid */}
      <div style={{ padding: '0 22px 32px', display: 'grid', gridTemplateColumns: '1fr 1fr', columnGap: 14, rowGap: 24 }}>
        {recipes.map((r, i) => (
          <div key={i}>
            <ImgPlaceholder h={130} radius={4} tone={r.tone} label="" />
            <div style={{ marginTop: 8 }}>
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

Object.assign(window, { AuthScreen, HomeEmpty, HomePlanned, AddRecipeScreen });
