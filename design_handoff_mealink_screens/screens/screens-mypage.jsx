// MyPage + Settings + Calendar (Editorial Calm v2)

function MyPageScreen() {
  return (
    <PhoneScreen tab="mypage" bg={ML.bg}>
      <div style={{ padding: '20px 22px 22px', display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
        <div>
          <Eyebrow>Today · Health</Eyebrow>
          <Display size={28} style={{ marginTop: 8 }}>食生活の<br/>記録。</Display>
        </div>
        <div style={{
          width: 32, height: 32, border: `0.5px solid ${ML.hairlineStrong}`,
          borderRadius: 4, display: 'flex', alignItems: 'center', justifyContent: 'center',
        }}>
          <Icon name="gear" size={16} color={ML.ink} stroke={1.4} />
        </div>
      </div>

      <Hairline />

      {/* Big score block */}
      <div style={{ padding: '28px 22px 32px' }}>
        <Eyebrow>Today's score</Eyebrow>
        <div style={{ display: 'flex', alignItems: 'baseline', gap: 10, marginTop: 8 }}>
          <span style={{
            fontFamily: FONT_SERIF, fontSize: 96, fontWeight: 500,
            color: ML.ink, lineHeight: 0.9, letterSpacing: '-0.04em',
          }}>78</span>
          <span style={{
            fontFamily: FONT_SANS, fontSize: 14, color: ML.sub,
            letterSpacing: 0.5,
          }}>/ 100</span>
          <div style={{ flex: 1 }} />
          <span style={{ fontSize: 12, color: ML.sage, fontWeight: 600, letterSpacing: 0.5 }}>↑ +6 from yesterday</span>
        </div>
        <div style={{
          marginTop: 14, padding: '12px 16px',
          background: ML.surface, borderLeft: `2px solid ${ML.ink}`,
          fontFamily: FONT_SERIF, fontSize: 13, color: ML.ink,
        }}>あと野菜を一品食べると、バランスが整います。</div>
      </div>

      <Hairline />

      {/* Nutrition */}
      <div style={{ padding: '28px 22px 0' }}>
        <SectionHead eyebrow="Nutrition" title="栄養バランス" />
        {[
          ['Protein', 'タンパク質', 0.75],
          ['Fat', '脂質', 0.60],
          ['Carbs', '炭水化物', 0.85],
          ['Fiber', '食物繊維', 0.45],
          ['Vitamins', 'ビタミン', 0.70],
        ].map(([en, jp, v], i) => (
          <div key={i} style={{ marginBottom: 16 }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', marginBottom: 6 }}>
              <div style={{ display: 'flex', alignItems: 'baseline', gap: 10 }}>
                <span style={{ fontFamily: FONT_SANS, fontSize: 11, color: ML.muted, fontWeight: 600, letterSpacing: 0.8, textTransform: 'uppercase' }}>{en}</span>
                <span style={{ fontFamily: FONT_SERIF, fontSize: 14, color: ML.ink }}>{jp}</span>
              </div>
              <span style={{ fontFamily: FONT_NUM, fontSize: 13, color: ML.ink, fontWeight: 500 }}>{Math.round(v * 100)}<span style={{ fontSize: 10, color: ML.sub }}>%</span></span>
            </div>
            <div style={{ height: 1, background: ML.hairline, position: 'relative' }}>
              <div style={{ position: 'absolute', top: -0.5, left: 0, height: 2, width: `${v*100}%`, background: ML.ink }} />
            </div>
          </div>
        ))}
      </div>

      {/* Meals */}
      <div style={{ padding: '24px 22px 0' }}>
        <SectionHead eyebrow="Today's meals" title="今日の食事" />
        {[
          { tag: '朝 · MORNING', menu: 'トースト・目玉焼き' },
          { tag: '昼 · NOON', menu: 'コンビニ弁当' },
          { tag: '夜 · EVENING', menu: '未記録', muted: true },
        ].map((m, i, arr) => (
          <div key={i} style={{
            display: 'flex', alignItems: 'center', gap: 16,
            padding: '14px 0',
            borderTop: i === 0 ? `0.5px solid ${ML.hairline}` : 'none',
            borderBottom: `0.5px solid ${ML.hairline}`,
          }}>
            <div style={{ width: 100 }}>
              <Eyebrow>{m.tag}</Eyebrow>
            </div>
            <div style={{ flex: 1, fontFamily: FONT_SERIF, fontSize: 15, color: m.muted ? ML.muted : ML.ink }}>{m.menu}</div>
            <Icon name="chev" size={14} color={ML.muted} stroke={1.4} />
          </div>
        ))}
      </div>

      {/* Calendar entry */}
      <div style={{ padding: '28px 22px 32px' }}>
        <div style={{
          display: 'flex', alignItems: 'center', gap: 16,
          padding: '18px 0', borderTop: `0.5px solid ${ML.hairlineStrong}`,
          borderBottom: `0.5px solid ${ML.hairlineStrong}`,
        }}>
          <Icon name="calendar" size={22} color={ML.ink} stroke={1.4} />
          <div style={{ flex: 1, minWidth: 0 }}>
            <Eyebrow>Calendar</Eyebrow>
            <div style={{ fontFamily: FONT_SERIF, fontSize: 15, color: ML.ink, marginTop: 3 }}>食事カレンダーを開く</div>
          </div>
          <Icon name="chev" size={16} color={ML.ink} stroke={1.4} />
        </div>
      </div>
    </PhoneScreen>
  );
}

// ────────────────────────────────────────────────────────────
function SettingsScreen() {
  return (
    <PhoneScreen bg={ML.bg}>
      <div style={{ padding: '14px 22px', display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
        <Icon name="back" size={20} color={ML.ink} stroke={1.4} />
        <Eyebrow>Settings</Eyebrow>
        <div style={{ width: 20 }} />
      </div>

      <Hairline />

      <div style={{ padding: '24px 22px 0' }}>
        <Eyebrow>Account</Eyebrow>
        <Display size={26} style={{ marginTop: 8 }}>設定。</Display>

        <div style={{ marginTop: 24, padding: '16px 0', borderTop: `0.5px solid ${ML.hairline}`, borderBottom: `0.5px solid ${ML.hairline}`, display: 'flex', alignItems: 'center', gap: 16 }}>
          <div style={{
            width: 44, height: 44, borderRadius: 22,
            border: `0.5px solid ${ML.hairlineStrong}`,
            display: 'flex', alignItems: 'center', justifyContent: 'center',
          }}>
            <Icon name="user" size={20} color={ML.ink} stroke={1.4} />
          </div>
          <div style={{ flex: 1, minWidth: 0 }}>
            <div style={{ fontFamily: FONT_SERIF, fontSize: 15, color: ML.ink }}>you@example.com</div>
            <Eyebrow>Signed in</Eyebrow>
          </div>
        </div>
      </div>

      <div style={{ padding: '32px 22px 0' }}>
        <Eyebrow>Preferences</Eyebrow>
        <div style={{ marginTop: 12 }}>
          {[
            { l: '通知設定', en: 'Notifications', d: 'On' },
            { l: 'プライバシー', en: 'Privacy' },
            { l: '食の目標', en: 'Goals', d: '未設定' },
            { l: '人数設定', en: 'Servings', d: '2 people' },
          ].map((r, i, arr) => (
            <div key={i} style={{
              display: 'flex', alignItems: 'center', gap: 14,
              padding: '16px 0',
              borderTop: `0.5px solid ${ML.hairline}`,
              borderBottom: i === arr.length - 1 ? `0.5px solid ${ML.hairline}` : 'none',
            }}>
              <div style={{ flex: 1 }}>
                <div style={{ fontFamily: FONT_SERIF, fontSize: 15, color: ML.ink }}>{r.l}</div>
                <Eyebrow>{r.en}</Eyebrow>
              </div>
              {r.d && <span style={{ fontFamily: FONT_NUM, fontSize: 12, color: ML.sub, letterSpacing: 0.3 }}>{r.d}</span>}
              <Icon name="chev" size={14} color={ML.muted} stroke={1.4} />
            </div>
          ))}
        </div>
      </div>

      <div style={{ padding: '32px 22px 32px' }}>
        <ButtonGhost full style={{ borderColor: ML.clay, color: ML.clay }}>ログアウト</ButtonGhost>
      </div>
    </PhoneScreen>
  );
}

// ────────────────────────────────────────────────────────────
function CalendarScreen() {
  const days = Array.from({ length: 35 }, (_, i) => {
    const day = i - 3;
    return day > 0 && day <= 31 ? day : null;
  });
  const today = 16;
  const recorded = [3, 5, 7, 8, 9, 10, 12, 13, 14, 15];

  return (
    <PhoneScreen bg={ML.bg}>
      <div style={{ padding: '14px 22px', display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
        <Icon name="close" size={20} color={ML.ink} stroke={1.4} />
        <Eyebrow>Calendar</Eyebrow>
        <div style={{ width: 20 }} />
      </div>

      <Hairline />

      <div style={{ padding: '24px 22px 0' }}>
        <Eyebrow>2026 · May</Eyebrow>
        <Display size={34} style={{ marginTop: 8 }}>5月。</Display>

        {/* Month nav */}
        <div style={{ marginTop: 18, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 14 }}>
            <Icon name="back" size={16} color={ML.ink} stroke={1.4} />
            <Icon name="chev" size={16} color={ML.muted} stroke={1.4} />
          </div>
          <span style={{ fontFamily: FONT_NUM, fontSize: 12, color: ML.sub, letterSpacing: 0.5 }}>RECORDED · 10 days</span>
        </div>

        {/* Day headers */}
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(7, 1fr)', marginTop: 18, paddingBottom: 10, borderBottom: `0.5px solid ${ML.hairline}` }}>
          {['Sun','Mon','Tue','Wed','Thu','Fri','Sat'].map((d, i) => (
            <div key={i} style={{
              textAlign: 'center', fontFamily: FONT_SANS, fontSize: 9,
              fontWeight: 600, letterSpacing: 0.8, textTransform: 'uppercase',
              color: i === 0 ? ML.clay : i === 6 ? ML.sub : ML.muted,
            }}>{d}</div>
          ))}
        </div>

        {/* Grid */}
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(7, 1fr)' }}>
          {days.map((d, i) => {
            const isToday = d === today;
            const hasRec = d && recorded.includes(d);
            return (
              <div key={i} style={{
                aspectRatio: '1', position: 'relative',
                borderRight: (i + 1) % 7 !== 0 ? `0.5px solid ${ML.hairline}` : 'none',
                borderBottom: `0.5px solid ${ML.hairline}`,
                padding: 6, opacity: d ? 1 : 0.3,
                background: isToday ? ML.ink : 'transparent',
              }}>
                {d && (
                  <>
                    <div style={{
                      fontFamily: FONT_NUM, fontSize: 13, fontWeight: isToday ? 600 : 400,
                      color: isToday ? ML.bg : ML.ink,
                      letterSpacing: 0.3,
                    }}>{d}</div>
                    {hasRec && !isToday && (
                      <div style={{
                        position: 'absolute', bottom: 6, left: 6,
                        width: 4, height: 4, borderRadius: 2, background: ML.ink,
                      }} />
                    )}
                  </>
                )}
              </div>
            );
          })}
        </div>
      </div>

      {/* Selected day detail */}
      <div style={{ padding: '24px 22px 32px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline' }}>
          <div>
            <Eyebrow>Thursday · 5月15日</Eyebrow>
            <div style={{ fontFamily: FONT_SERIF, fontSize: 18, color: ML.ink, marginTop: 4 }}>記録済み 2品</div>
          </div>
          <Metric value="82" label="Score" />
        </div>

        <div style={{ marginTop: 16, display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
          {[
            { n: '豚バラ蒸し煮', tone: 'warm', cat: '主菜' },
            { n: 'ほうれん草おひたし', tone: 'sage', cat: '副菜' },
          ].map((r, i) => (
            <div key={i}>
              <ImgPlaceholder h={110} radius={4} tone={r.tone} label="" />
              <div style={{ marginTop: 8 }}>
                <Eyebrow>{r.cat}</Eyebrow>
                <div style={{ fontFamily: FONT_SERIF, fontSize: 13, color: ML.ink, marginTop: 3 }}>{r.n}</div>
              </div>
            </div>
          ))}
        </div>
      </div>
    </PhoneScreen>
  );
}

Object.assign(window, { MyPageScreen, SettingsScreen, CalendarScreen });
