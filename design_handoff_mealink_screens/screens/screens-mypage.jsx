// MyPage tab (HealthLog) + Settings + Calendar

function MyPageScreen() {
  return (
    <PhoneScreen tab="mypage" bg={ML.bgMint}>
      <div style={{ padding: '20px 16px 24px' }}>
        {/* Settings pill */}
        <div style={{ display: 'flex', justifyContent: 'flex-end', marginBottom: 8 }}>
          <div style={{
            display: 'inline-flex', alignItems: 'center', gap: 4,
            background: '#fff', padding: '7px 12px', borderRadius: 999,
            border: '1px solid rgba(255,255,255,0.75)',
            boxShadow: '0 4px 10px rgba(45,58,58,0.12)',
            fontSize: 12, fontWeight: 600, color: ML.secondary,
          }}>⚙️ 設定</div>
        </div>

        {/* Score card */}
        <Card style={{ padding: '28px 16px', textAlign: 'center' }}>
          <ScoreRing score={78} />
          <div style={{ fontSize: 14, fontWeight: 600, color: ML.textLight, marginTop: 16 }}>今日の健康スコア</div>
          <div style={{
            marginTop: 14, padding: '10px 16px', background: ML.primaryLight,
            color: ML.primaryDark, borderRadius: 999,
            display: 'inline-block', fontSize: 12, fontWeight: 600,
          }}>💡 あと野菜を一品食べましょう！</div>
        </Card>

        {/* Nutrition */}
        <Card style={{ marginTop: 14 }} pad={18}>
          <div style={{ fontSize: 15, fontWeight: 700, marginBottom: 12 }}>栄養バランス</div>
          {[
            ['タンパク質', 0.75, ML.success],
            ['脂質', 0.60, ML.warning],
            ['炭水化物', 0.85, ML.success],
            ['食物繊維', 0.45, ML.danger],
            ['ビタミン', 0.70, ML.success],
          ].map(([n, v, c], i) => (
            <div key={i} style={{ marginBottom: 10 }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: 12, marginBottom: 4 }}>
                <span>{n}</span><span style={{ fontWeight: 700 }}>{Math.round(v*100)}%</span>
              </div>
              <div style={{ height: 8, background: ML.border, borderRadius: 4, overflow: 'hidden' }}>
                <div style={{ width: `${v*100}%`, height: '100%', background: c, borderRadius: 4 }} />
              </div>
            </div>
          ))}
        </Card>

        {/* Meals */}
        <Card style={{ marginTop: 14 }} pad={18}>
          <div style={{ fontSize: 15, fontWeight: 700, marginBottom: 12 }}>今日の食事</div>
          {[
            { t: '朝', icon: '☀️', menu: 'トースト・目玉焼き' },
            { t: '昼', icon: '☕', menu: 'コンビニ弁当' },
            { t: '夜', icon: '🌙', menu: '未入力', muted: true },
          ].map((m, i, arr) => (
            <div key={i} style={{
              display: 'flex', gap: 12, alignItems: 'center',
              padding: '10px 0',
              borderBottom: i < arr.length - 1 ? `1px solid ${ML.border}` : 'none',
            }}>
              <div style={{
                width: 36, height: 36, borderRadius: 10, background: ML.bg,
                display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 18,
              }}>{m.icon}</div>
              <div style={{ flex: 1 }}>
                <div style={{ fontSize: 11, color: ML.textLight }}>{m.t}</div>
                <div style={{ fontSize: 14, fontWeight: 600, color: m.muted ? ML.textLight : ML.text, marginTop: 2 }}>{m.menu}</div>
              </div>
              <div style={{ fontSize: 16, color: ML.textLight }}>›</div>
            </div>
          ))}
        </Card>

        {/* Calendar entry */}
        <Card style={{ marginTop: 14 }} pad={18}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 12 }}>
            <div style={{ fontSize: 15, fontWeight: 700 }}>食事カレンダー</div>
            <div style={{ fontSize: 12, fontWeight: 600, color: ML.primary }}>開く ›</div>
          </div>
          <div style={{ display: 'flex', gap: 14, alignItems: 'center' }}>
            <div style={{ fontSize: 32, color: ML.accent }}>📅</div>
            <div>
              <div style={{ fontSize: 13, fontWeight: 600 }}>記録した食事を確認</div>
              <div style={{ fontSize: 11, color: ML.textLight, marginTop: 2 }}>月別のカレンダーで表示</div>
            </div>
          </div>
        </Card>
      </div>
    </PhoneScreen>
  );
}

function ScoreRing({ score = 78 }) {
  const r = 50, c = 2 * Math.PI * r;
  const offset = c - (score / 100) * c;
  return (
    <div style={{ position: 'relative', width: 120, height: 120, margin: '0 auto' }}>
      <svg width="120" height="120">
        <circle cx="60" cy="60" r={r} stroke={ML.border} strokeWidth="10" fill="none" />
        <circle cx="60" cy="60" r={r} stroke={ML.success} strokeWidth="10" fill="none"
          strokeDasharray={c} strokeDashoffset={offset} strokeLinecap="round"
          transform="rotate(-90 60 60)" />
      </svg>
      <div style={{
        position: 'absolute', inset: 0, display: 'flex', flexDirection: 'column',
        alignItems: 'center', justifyContent: 'center',
      }}>
        <div style={{ fontSize: 36, fontWeight: 800, lineHeight: 1 }}>{score}</div>
        <div style={{ fontSize: 10, color: ML.textLight, marginTop: 2 }}>/ 100</div>
      </div>
    </div>
  );
}

// ────────────────────────────────────────────────────────────
function SettingsScreen() {
  return (
    <PhoneScreen bg="#EFEFF4">
      <div style={{ padding: '8px 0 0' }}>
        <div style={{ padding: '8px 16px', display: 'flex', alignItems: 'center', gap: 12 }}>
          <div style={{ fontSize: 22, color: ML.primary }}>‹</div>
          <div style={{ fontSize: 16, fontWeight: 700, flex: 1, textAlign: 'center', marginRight: 22 }}>設定</div>
        </div>

        <div style={{ padding: '16px 16px 0' }}>
          {/* Profile */}
          <div style={{ background: '#fff', borderRadius: 14, padding: 16, display: 'flex', gap: 14, alignItems: 'center' }}>
            <div style={{
              width: 56, height: 56, borderRadius: 28, background: ML.accent,
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              color: '#fff', fontSize: 24,
            }}>👤</div>
            <div>
              <div style={{ fontSize: 15, fontWeight: 700 }}>you@example.com</div>
              <div style={{ fontSize: 11, color: ML.textLight, marginTop: 2 }}>ログイン中</div>
            </div>
          </div>

          {/* Settings list */}
          <div style={{ marginTop: 20, fontSize: 11, color: ML.textLight, padding: '0 16px 6px', textTransform: 'uppercase', letterSpacing: 0.5 }}>環境設定</div>
          <div style={{ background: '#fff', borderRadius: 14, overflow: 'hidden' }}>
            {[
              { icon: '🔔', label: '通知設定', detail: 'オン' },
              { icon: '🔒', label: 'プライバシー設定' },
              { icon: '🎯', label: '食の目標を設定' },
              { icon: '👥', label: '人数設定', detail: '2人' },
            ].map((r, i, arr) => (
              <div key={i} style={{
                display: 'flex', alignItems: 'center', padding: '14px 16px',
                borderBottom: i < arr.length - 1 ? `0.5px solid ${ML.border}` : 'none',
              }}>
                <div style={{ width: 30, height: 30, borderRadius: 7, background: '#F5F5F5', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 14, marginRight: 12 }}>{r.icon}</div>
                <div style={{ flex: 1, fontSize: 15 }}>{r.label}</div>
                {r.detail && <div style={{ fontSize: 14, color: ML.textLight, marginRight: 6 }}>{r.detail}</div>}
                <div style={{ color: '#C7C7CC', fontSize: 14 }}>›</div>
              </div>
            ))}
          </div>

          <div style={{ marginTop: 20, fontSize: 11, color: ML.textLight, padding: '0 16px 6px', textTransform: 'uppercase', letterSpacing: 0.5 }}>アカウント</div>
          <div style={{ background: '#fff', borderRadius: 14, padding: '14px 16px', textAlign: 'center', color: ML.danger, fontSize: 15, fontWeight: 600 }}>
            ログアウト
          </div>
        </div>
      </div>
    </PhoneScreen>
  );
}

// ────────────────────────────────────────────────────────────
function CalendarScreen() {
  const days = Array.from({ length: 35 }, (_, i) => {
    const day = i - 3; // first row offset
    return day > 0 && day <= 31 ? day : null;
  });
  const today = 16;
  const recorded = [3, 5, 7, 8, 9, 10, 12, 13, 14, 15];
  const recipeTones = ['warm', 'green', 'sand', 'sky', 'mint'];
  return (
    <PhoneScreen bg="#F5F5F5">
      <div style={{ padding: '8px 16px 4px', display: 'flex', alignItems: 'center', gap: 12 }}>
        <div style={{ fontSize: 22 }}>×</div>
        <div style={{ flex: 1, fontSize: 16, fontWeight: 700, textAlign: 'center', marginRight: 22 }}>食事カレンダー</div>
      </div>

      <div style={{ padding: '4px 16px 24px' }}>
        {/* Month nav */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '12px 4px' }}>
          <div style={{ fontSize: 18, color: ML.textLight }}>‹</div>
          <div style={{ fontSize: 18, fontWeight: 700 }}>2026年 5月</div>
          <div style={{ fontSize: 18, color: ML.textLight }}>›</div>
        </div>

        {/* Day headers */}
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(7, 1fr)', gap: 4, marginBottom: 4 }}>
          {['日','月','火','水','木','金','土'].map((d, i) => (
            <div key={i} style={{ textAlign: 'center', fontSize: 11, fontWeight: 600, color: i === 0 ? ML.danger : i === 6 ? '#2196F3' : ML.textLight, padding: 4 }}>{d}</div>
          ))}
        </div>

        {/* Cells */}
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(7, 1fr)', gap: 4 }}>
          {days.map((d, i) => {
            const isToday = d === today;
            const hasRec = d && recorded.includes(d);
            return (
              <div key={i} style={{
                aspectRatio: '1', background: isToday ? ML.primaryLight : '#fff',
                border: isToday ? `2px solid ${ML.primary}` : `1px solid ${ML.border}`,
                borderRadius: 8, position: 'relative', padding: 4,
                opacity: d ? 1 : 0.3,
              }}>
                {d && (
                  <>
                    <div style={{ fontSize: 11, fontWeight: isToday ? 700 : 500, color: isToday ? ML.primary : ML.text }}>{d}</div>
                    {hasRec && (
                      <div style={{
                        position: 'absolute', bottom: 4, left: 4, right: 4, height: 16,
                        borderRadius: 4,
                        background: `repeating-linear-gradient(135deg, ${ML.primaryLight} 0 4px, ${ML.primary}33 4px 8px)`,
                      }} />
                    )}
                  </>
                )}
              </div>
            );
          })}
        </div>

        {/* Selected day detail */}
        <Card style={{ marginTop: 16 }} pad={16}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 12 }}>
            <div>
              <div style={{ fontSize: 16, fontWeight: 700 }}>5月15日(木)</div>
              <div style={{ fontSize: 11, color: ML.textLight, marginTop: 2 }}>記録済み · 2品</div>
            </div>
            <div style={{
              fontSize: 11, fontWeight: 700, color: ML.success,
              padding: '4px 10px', background: ML.successBg, borderRadius: 999,
            }}>スコア 82</div>
          </div>
          <div style={{ display: 'flex', gap: 10 }}>
            {['warm', 'green'].map((t, i) => (
              <div key={i} style={{ flex: 1 }}>
                <ImgPlaceholder w="100%" h={80} radius={10} tone={t} label="" />
                <div style={{ fontSize: 12, fontWeight: 600, marginTop: 6 }}>{i === 0 ? '豚バラ蒸し煮' : 'ほうれん草おひたし'}</div>
              </div>
            ))}
          </div>
        </Card>
      </div>
    </PhoneScreen>
  );
}

Object.assign(window, { MyPageScreen, SettingsScreen, CalendarScreen });
