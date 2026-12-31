-- mealink 定番レシピ追加SQL（2026-12-31、日常レシピ105件のタイトル参考・手順は自作、実行済み（2026-12-31、master 200→249、49件追加・38件は既存同名でスキップ。材料・手順の欠け0件））
-- 冪等: 同名masterレシピがあればスキップ。servings=2、調味料も recipe_ingredients に含む
-- 材料は normalized_name で食材マスタを引く（マスタに無い材料はその行だけ入らない）
begin;

-- 1. 肉じゃが
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '肉じゃが', '牛肉と野菜を甘辛く煮含めた家庭の定番おかず', 35, 2, 'japanese', 'master', 'にくじゃが', 'main', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '肉じゃが')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('牛肉','g',200::numeric,null), ('じゃがいも','個',3::numeric,null), ('玉ねぎ','個',1::numeric,null), ('にんじん','本',1::numeric,null), ('さやいんげん','g',30::numeric,null), ('サラダ油','大さじ',1::numeric,null), ('しょうゆ','大さじ',3::numeric,null), ('みりん','大さじ',2::numeric,null), ('砂糖','大さじ',2::numeric,null), ('酒','大さじ',2::numeric,null), ('だしの素','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','じゃがいもは皮をむいて大きめに切り、水にさらす。玉ねぎはくし形、にんじんは乱切りにし、牛肉は食べやすく切る。',null), (2,'炒める','鍋にサラダ油を熱し、牛肉を炒めて色が変わったら野菜を加えて油が回るまで炒める。',null), (3,'煮る','水とだしの素、酒、砂糖、みりんを加え、落としぶたをして中火で15分ほど煮る。',null), (4,'仕上げ','しょうゆを加えてさらに10分煮、さやいんげんを加えて2分ほど火を通したら火を止めて味をなじませる。','一度冷ますと味がより染み込む')) as v(step_number, title, description, tips);

-- 2. 豚肉の生姜焼き
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '豚肉の生姜焼き', 'しょうがの香りが食欲をそそるごはんに合う一品', 15, 2, 'japanese', 'master', 'ぶたにくのしょうがやき', 'main', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '豚肉の生姜焼き')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('豚ロース','g',250::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('しょうが','g',15::numeric,null), ('小麦粉','大さじ',1::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('みりん','大さじ',1::numeric,null), ('酒','大さじ',1::numeric,null), ('砂糖','小さじ',1::numeric,null), ('サラダ油','大さじ',1::numeric,null), ('キャベツ','g',100::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','玉ねぎは薄切りにし、しょうがはすりおろす。しょうゆ、みりん、酒、砂糖、しょうがを混ぜてタレを作る。',null), (2,'肉を焼く','豚肉に小麦粉を薄くまぶし、サラダ油を熱したフライパンで両面を焼く。','小麦粉でタレがよく絡む'), (3,'玉ねぎを加える','玉ねぎを加えてしんなりするまで炒め合わせる。',null), (4,'仕上げ','タレを回し入れ、全体に照りが出るまで煮絡めて千切りキャベツと盛る。','タレは焦げやすいので強火で一気に絡める')) as v(step_number, title, description, tips);

-- 3. ぶり大根
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ぶり大根', '脂ののったぶりと味の染みた大根の煮物', 40, 2, 'japanese', 'master', 'ぶりだいこん', 'main', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = 'ぶり大根')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('ぶり','枚',2::numeric,null), ('大根','g',300::numeric,null), ('しょうが','g',10::numeric,null), ('しょうゆ','大さじ',3::numeric,null), ('みりん','大さじ',2::numeric,null), ('砂糖','大さじ',2::numeric,null), ('酒','大さじ',3::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','大根は2cm厚さの輪切りにして面取りし、米のとぎ汁か水で下ゆでする。ぶりは熱湯をかけて霜降りにする。','霜降りで臭みが取れる'), (2,'煮る','鍋に水、酒、砂糖、みりん、薄切りのしょうがを入れて煮立て、大根とぶりを加える。',null), (3,'味付け','落としぶたをして弱めの中火で15分煮、しょうゆを加えてさらに10分煮る。',null), (4,'仕上げ','火を止めてしばらく置き、味をなじませてから器に盛る。',null)) as v(step_number, title, description, tips);

-- 4. 豆腐とわかめのみそ汁
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '豆腐とわかめのみそ汁', '毎日の食卓に欠かせないシンプルなみそ汁', 10, 2, 'japanese', 'master', 'とうふとわかめのみそしる', 'soup', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '豆腐とわかめのみそ汁')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('豆腐','丁',0.5::numeric,null), ('乾燥わかめ','g',5::numeric,null), ('味噌','大さじ',1.5::numeric,null), ('だしの素','小さじ',1::numeric,null), ('小ねぎ',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','豆腐はさいの目に切り、乾燥わかめは水で戻して水気を切る。',null), (2,'煮る','鍋に水とだしの素を入れて温め、豆腐を加えてひと煮立ちさせる。',null), (3,'仕上げ','火を弱めて味噌を溶き入れ、わかめを加えて温まったら器に注ぎ、小ねぎを散らす。','味噌を入れたら沸騰させない')) as v(step_number, title, description, tips);

-- 5. 筑前煮
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '筑前煮', '根菜と鶏肉を甘辛く煮た具だくさんの煮物', 45, 2, 'japanese', 'master', 'ちくぜんに', 'main', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = '筑前煮')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('鶏もも肉','g',250::numeric,null), ('れんこん','g',150::numeric,null), ('ごぼう','本',1::numeric,null), ('にんじん','本',1::numeric,null), ('さといも','個',4::numeric,null), ('干ししいたけ','個',4::numeric,null), ('こんにゃく','g',100::numeric,null), ('さやいんげん','g',30::numeric,null), ('ごま油','大さじ',1::numeric,null), ('しょうゆ','大さじ',3::numeric,null), ('みりん','大さじ',2::numeric,null), ('砂糖','大さじ',2::numeric,null), ('酒','大さじ',2::numeric,null), ('だしの素','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','干ししいたけは水で戻して半分に切る。鶏肉は一口大、根菜は乱切りにし、こんにゃくは手でちぎって下ゆでする。',null), (2,'炒める','鍋にごま油を熱し、鶏肉を炒めてから根菜、しいたけ、こんにゃくを加えて炒める。',null), (3,'煮る','水、だしの素、酒、砂糖、みりんを加え、落としぶたをして中火で15分煮る。',null), (4,'仕上げ','しょうゆを加えてさらに10分煮、さやいんげんを加えて火を通し、煮汁が少なくなるまで煮含める。',null)) as v(step_number, title, description, tips);

-- 6. 鶏もも肉の照り焼き
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鶏もも肉の照り焼き', '甘辛いタレで照りよく焼いた鶏肉のおかず', 20, 2, 'japanese', 'master', 'とりももにくのてりやき', 'main', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '鶏もも肉の照り焼き')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('鶏もも肉','g',300::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('みりん','大さじ',2::numeric,null), ('砂糖','大さじ',1::numeric,null), ('酒','大さじ',1::numeric,null), ('サラダ油','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','鶏肉は厚みを均一に開き、皮目にフォークで穴をあける。調味料を混ぜてタレを作る。',null), (2,'焼く','サラダ油を熱したフライパンに皮目を下にして入れ、押さえながら中火でこんがり焼く。','皮目をしっかり焼くと香ばしい'), (3,'蒸し焼き','裏返して酒を振り、ふたをして弱火で5分蒸し焼きにする。',null), (4,'仕上げ','余分な油を拭き、タレを加えて煮絡め、食べやすく切って盛る。',null)) as v(step_number, title, description, tips);

-- 7. さばの味噌煮
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'さばの味噌煮', '濃厚な味噌だれで煮たさばの定番料理', 25, 2, 'japanese', 'master', 'さばのみそに', 'main', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'さばの味噌煮')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('さば','枚',2::numeric,null), ('しょうが','g',10::numeric,null), ('長ねぎ','本',0.5::numeric,null), ('味噌','大さじ',2::numeric,null), ('みりん','大さじ',2::numeric,null), ('砂糖','大さじ',1::numeric,null), ('酒','大さじ',3::numeric,null), ('しょうゆ','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','さばの皮目に切り込みを入れ、熱湯をかけて臭みを取る。しょうがは薄切り、長ねぎは斜め切りにする。',null), (2,'煮汁を作る','鍋に水、酒、みりん、砂糖、しょうがを入れて煮立て、さばを皮目を上にして並べる。',null), (3,'煮る','落としぶたをして中火で8分ほど煮る。',null), (4,'仕上げ','味噌としょうゆを煮汁で溶いて加え、長ねぎも入れて5分煮て味を絡める。','味噌は最後に加えると香りが残る')) as v(step_number, title, description, tips);

-- 8. 豚の角煮
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '豚の角煮', 'じっくり煮てとろける食感に仕上げる豚バラの煮物', 90, 2, 'japanese', 'master', 'ぶたのかくに', 'main', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = '豚の角煮')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('豚バラ肉','g',400::numeric,null), ('しょうが','g',15::numeric,null), ('長ねぎ','本',1::numeric,null), ('卵','個',2::numeric,null), ('しょうゆ','大さじ',3::numeric,null), ('みりん','大さじ',2::numeric,null), ('砂糖','大さじ',2::numeric,null), ('酒','大さじ',3::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ゆで','豚バラ肉は大きめに切り、フライパンで表面を焼いてから水で30分下ゆでして脂を落とす。',null), (2,'煮る','ゆで汁を捨て、新しい水に酒、砂糖、薄切りのしょうが、長ねぎの青い部分を加えて弱火で40分煮る。',null), (3,'味付け','しょうゆとみりんを加えてさらに20分煮、ゆで卵も加えて味を含ませる。',null), (4,'仕上げ','火を止めて冷まし、固まった脂を取り除いてから温め直して盛る。','冷ますと余分な脂が取りやすい')) as v(step_number, title, description, tips);

-- 9. 手羽元と大根の煮物
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '手羽元と大根の煮物', '手羽元の旨みが大根に染みたほっとする煮物', 40, 2, 'japanese', 'master', 'てばもととだいこんのにもの', 'main', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '手羽元と大根の煮物')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('鶏手羽元','本',6::numeric,null), ('大根','g',300::numeric,null), ('しょうが','g',10::numeric,null), ('しょうゆ','大さじ',3::numeric,null), ('みりん','大さじ',2::numeric,null), ('砂糖','大さじ',1::numeric,null), ('酒','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','大根は大きめの乱切りにし、手羽元は骨に沿って切り込みを入れる。',null), (2,'焼く','鍋で手羽元の表面を焼き、薄切りのしょうがと大根を加えて炒める。',null), (3,'煮る','水、酒、砂糖、みりんを加え、落としぶたをして中火で20分煮る。',null), (4,'仕上げ','しょうゆを加えてさらに10分煮て、大根が柔らかくなったら器に盛る。',null)) as v(step_number, title, description, tips);

-- 10. かぼちゃの煮物
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'かぼちゃの煮物', 'ほくほく甘いかぼちゃのやさしい味わいの煮物', 20, 2, 'japanese', 'master', 'かぼちゃのにもの', 'side', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'かぼちゃの煮物')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('かぼちゃ','g',300::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('みりん','大さじ',1::numeric,null), ('砂糖','大さじ',1::numeric,null), ('だしの素','小さじ',0.5::numeric,null), ('塩',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','かぼちゃは種を取り、一口大に切って皮にところどころ切り込みを入れる。',null), (2,'煮る','鍋に皮目を下にして並べ、水、だしの素、砂糖、みりん、塩を加えて中火にかける。',null), (3,'仕上げ','煮立ったら弱火にして落としぶたをし、しょうゆを加えて10分ほど煮て火を止め、味をなじませる。','煮崩れを防ぐため混ぜすぎない')) as v(step_number, title, description, tips);

-- 11. ほうれん草の胡麻和え
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ほうれん草の胡麻和え', 'すりごまの香ばしさが楽しめる定番の小鉢', 10, 2, 'japanese', 'master', 'ほうれんそうのごまあえ', 'side', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'ほうれん草の胡麻和え')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('ほうれん草','g',200::numeric,null), ('すりごま','大さじ',2::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('砂糖','小さじ',2::numeric,null), ('塩',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'ゆでる','ほうれん草は塩を加えた熱湯でさっとゆで、冷水に取って水気をしっかり絞る。','ゆですぎないのが色よく仕上げるコツ'), (2,'切る','根元を切り落とし、3〜4cm長さに切る。',null), (3,'和える','すりごま、しょうゆ、砂糖を混ぜた衣でほうれん草を和えて器に盛る。',null)) as v(step_number, title, description, tips);

-- 12. きんぴらごぼう
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'きんぴらごぼう', 'ごぼうとにんじんを甘辛く炒めた常備菜', 20, 2, 'japanese', 'master', 'きんぴらごぼう', 'side', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'きんぴらごぼう')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('ごぼう','本',1::numeric,null), ('にんじん','本',0.5::numeric,null), ('ごま油','大さじ',1::numeric,null), ('しょうゆ','大さじ',1.5::numeric,null), ('みりん','大さじ',1::numeric,null), ('砂糖','小さじ',2::numeric,null), ('唐辛子',null,null::numeric,'適量'), ('白ごま','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','ごぼうはささがきにして水にさらし、にんじんは細切りにする。',null), (2,'炒める','フライパンにごま油と輪切りの唐辛子を熱し、ごぼうとにんじんをしんなりするまで炒める。',null), (3,'味付け','砂糖、みりん、しょうゆの順に加え、汁気がなくなるまで炒め煮にする。',null), (4,'仕上げ','火を止めて白ごまを振り、全体を混ぜて盛る。',null)) as v(step_number, title, description, tips);

-- 13. ひじきと大豆の煮物
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ひじきと大豆の煮物', 'ひじきと大豆、野菜を甘辛く煮た栄養たっぷりの小鉢', 25, 2, 'japanese', 'master', 'ひじきとだいずのにもの', 'side', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'ひじきと大豆の煮物')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('ひじき','g',15::numeric,null), ('大豆の水煮','g',100::numeric,null), ('にんじん','本',0.5::numeric,null), ('油揚げ','枚',1::numeric,null), ('ごま油','小さじ',1::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('みりん','大さじ',1::numeric,null), ('砂糖','大さじ',1::numeric,null), ('だしの素','小さじ',0.5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','ひじきは水で戻して洗い、水気を切る。にんじんと油揚げは細切りにする。',null), (2,'炒める','鍋にごま油を熱し、ひじき、にんじん、油揚げ、大豆を炒める。',null), (3,'煮る','水、だしの素、砂糖、みりん、しょうゆを加え、落としぶたをして中火で12分ほど煮る。',null), (4,'仕上げ','煮汁がほぼなくなるまで煮詰めて火を止める。',null)) as v(step_number, title, description, tips);

-- 14. 切り干し大根の煮物
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '切り干し大根の煮物', '切り干し大根の甘みを生かした素朴な煮物', 25, 2, 'japanese', 'master', 'きりぼしだいこんのにもの', 'side', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '切り干し大根の煮物')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('切り干し大根','g',30::numeric,null), ('にんじん','本',0.5::numeric,null), ('油揚げ','枚',1::numeric,null), ('しいたけ','個',2::numeric,null), ('ごま油','小さじ',1::numeric,null), ('しょうゆ','大さじ',1.5::numeric,null), ('みりん','大さじ',1::numeric,null), ('砂糖','小さじ',2::numeric,null), ('だしの素','小さじ',0.5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','切り干し大根は水で戻して絞り、食べやすく切る。にんじん、油揚げ、しいたけは細切りにする。','戻し汁を使うと甘みが増す'), (2,'炒める','鍋にごま油を熱し、切り干し大根と野菜、油揚げを炒める。',null), (3,'煮る','水、だしの素、砂糖、みりん、しょうゆを加え、落としぶたをして中火で12分煮る。',null), (4,'仕上げ','汁気が少なくなるまで煮て味をなじませる。',null)) as v(step_number, title, description, tips);

-- 15. ほうれん草の白和え
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ほうれん草の白和え', '豆腐の衣で野菜を和えたまろやかな小鉢', 20, 2, 'japanese', 'master', 'ほうれんそうのしらあえ', 'side', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'ほうれん草の白和え')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('ほうれん草','g',150::numeric,null), ('木綿豆腐','丁',0.5::numeric,null), ('にんじん','g',50::numeric,null), ('白ねりごま','大さじ',1::numeric,null), ('すりごま','大さじ',1::numeric,null), ('砂糖','大さじ',1::numeric,null), ('しょうゆ','小さじ',1::numeric,null), ('塩',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','木綿豆腐は重しをして水切りする。ほうれん草はゆでて絞り3cmに切り、にんじんは細切りにしてさっとゆでる。','豆腐の水切りが味ぼけを防ぐ'), (2,'衣を作る','豆腐をなめらかにつぶし、白ねりごま、すりごま、砂糖、しょうゆ、塩を混ぜる。',null), (3,'和える','野菜の水気をよく切って衣と和え、器に盛る。',null)) as v(step_number, title, description, tips);

-- 16. なめこと豆腐のみそ汁
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'なめこと豆腐のみそ汁', 'なめこのとろみが心地よいみそ汁', 10, 2, 'japanese', 'master', 'なめこととうふのみそしる', 'soup', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'なめこと豆腐のみそ汁')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('なめこ','袋',1::numeric,null), ('豆腐','丁',0.5::numeric,null), ('味噌','大さじ',1.5::numeric,null), ('だしの素','小さじ',1::numeric,null), ('小ねぎ',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','なめこはさっと洗って水気を切り、豆腐はさいの目に切る。',null), (2,'煮る','鍋に水とだしの素を温め、豆腐となめこを加えてひと煮立ちさせる。',null), (3,'仕上げ','火を弱めて味噌を溶き入れ、器に注いで小ねぎを散らす。','なめこは煮すぎるととろみが弱くなる')) as v(step_number, title, description, tips);

-- 17. あさりの味噌汁
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'あさりの味噌汁', 'あさりの旨みが広がる磯の香りのみそ汁', 15, 2, 'japanese', 'master', 'あさりのみそしる', 'soup', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'あさりの味噌汁')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('あさり','g',200::numeric,null), ('味噌','大さじ',1.5::numeric,null), ('酒','大さじ',1::numeric,null), ('小ねぎ',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','あさりは砂抜きして殻をこすり洗いする。',null), (2,'煮る','鍋に水、あさり、酒を入れて中火にかけ、殻が開いたらアクを取る。','あさりは水から入れると旨みが出る'), (3,'仕上げ','火を弱めて味噌を溶き入れ、器に注いで小ねぎを散らす。',null)) as v(step_number, title, description, tips);

-- 18. 豚汁
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '豚汁', '豚肉と根菜がたっぷり入った具だくさんのみそ汁', 30, 2, 'japanese', 'master', 'とんじる', 'soup', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '豚汁')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('豚バラ肉','g',150::numeric,null), ('大根','g',100::numeric,null), ('にんじん','本',0.5::numeric,null), ('じゃがいも','個',1::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('ごぼう','本',0.5::numeric,null), ('こんにゃく','g',50::numeric,null), ('長ねぎ','本',0.5::numeric,null), ('味噌','大さじ',2.5::numeric,null), ('ごま油','小さじ',1::numeric,null), ('だしの素','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','野菜は食べやすく切り、ごぼうはささがきにして水にさらす。豚肉は一口大に切る。',null), (2,'炒める','鍋にごま油を熱し、豚肉を炒めてから根菜とこんにゃくを加えて炒める。',null), (3,'煮る','水とだしの素を加え、野菜が柔らかくなるまで15分ほど煮てアクを取る。',null), (4,'仕上げ','火を弱めて味噌を溶き入れ、長ねぎを加えて温める。',null)) as v(step_number, title, description, tips);

-- 19. けんちん汁
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'けんちん汁', '根菜と豆腐を炒めて煮た精進料理の汁物', 30, 2, 'japanese', 'master', 'けんちんじる', 'soup', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'けんちん汁')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('大根','g',100::numeric,null), ('にんじん','本',0.5::numeric,null), ('さといも','個',2::numeric,null), ('ごぼう','本',0.5::numeric,null), ('こんにゃく','g',50::numeric,null), ('木綿豆腐','丁',0.5::numeric,null), ('油揚げ','枚',1::numeric,null), ('しいたけ','個',2::numeric,null), ('長ねぎ','本',0.5::numeric,null), ('ごま油','小さじ',1::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('塩','小さじ',0.5::numeric,null), ('だしの素','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','根菜は薄めのいちょう切りや半月切りにし、豆腐は手で崩す。油揚げとしいたけは細切りにする。',null), (2,'炒める','鍋にごま油を熱し、根菜、こんにゃく、しいたけ、油揚げを炒めてから豆腐を加える。','先に炒めると香ばしさが出る'), (3,'煮る','水とだしの素を加え、野菜が柔らかくなるまで15分煮る。',null), (4,'仕上げ','しょうゆと塩で味を調え、長ねぎを加えてひと煮立ちさせる。',null)) as v(step_number, title, description, tips);

-- 20. 長芋入りかきたま汁
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '長芋入りかきたま汁', '長芋のとろみとふんわり卵のやさしい汁物', 15, 2, 'japanese', 'master', 'ながいもいりかきたまじる', 'soup', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '長芋入りかきたま汁')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('長芋','g',100::numeric,null), ('卵','個',2::numeric,null), ('しいたけ','個',2::numeric,null), ('みつば',null,null::numeric,'適量'), ('しょうゆ','小さじ',2::numeric,null), ('みりん','小さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('だしの素','小さじ',1::numeric,null), ('片栗粉','小さじ',2::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','長芋は皮をむいてすりおろし、しいたけは薄切りにする。卵は溶いておく。',null), (2,'煮る','鍋に水、だしの素、しいたけを入れて煮立て、しょうゆ、みりん、塩で味を調える。',null), (3,'とろみをつける','水溶き片栗粉で軽くとろみをつけ、すりおろした長芋を加えて混ぜる。',null), (4,'仕上げ','煮立ったところに溶き卵を細く回し入れ、ふんわり固まったら火を止めてみつばをのせる。','卵を入れたら混ぜすぎない')) as v(step_number, title, description, tips);

-- 21. 肉豆腐
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '肉豆腐', '牛肉と豆腐を甘辛い煮汁で煮たすき焼き風のおかず', 25, 2, 'japanese', 'master', 'にくどうふ', 'main', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '肉豆腐')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('牛肉','g',200::numeric,null), ('木綿豆腐','丁',1::numeric,null), ('玉ねぎ','個',1::numeric,null), ('長ねぎ','本',1::numeric,null), ('しいたけ','個',4::numeric,null), ('サラダ油','小さじ',1::numeric,null), ('しょうゆ','大さじ',3::numeric,null), ('みりん','大さじ',2::numeric,null), ('砂糖','大さじ',1.5::numeric,null), ('酒','大さじ',2::numeric,null), ('だしの素','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','豆腐は大きめに切り、水切りする。玉ねぎはくし形、長ねぎは斜め切り、しいたけは軸を取る。',null), (2,'炒める','鍋にサラダ油を熱し、牛肉と玉ねぎを炒める。',null), (3,'煮る','水、だしの素、酒、砂糖、みりん、しょうゆを加え、豆腐としいたけを入れて中火で10分煮る。',null), (4,'仕上げ','長ねぎを加えて2分煮、味がなじんだら器に盛る。','豆腐は崩れないようそっと扱う')) as v(step_number, title, description, tips);

-- 22. だし巻き卵
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'だし巻き卵', 'だしの旨みがじゅわりと広がるふんわり卵焼き', 15, 2, 'japanese', 'master', 'だしまきたまご', 'side', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = 'だし巻き卵')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('卵','個',4::numeric,null), ('だしの素','小さじ',0.5::numeric,null), ('砂糖','小さじ',1::numeric,null), ('しょうゆ','小さじ',1::numeric,null), ('みりん','小さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('サラダ油',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'卵液を作る','卵を溶きほぐし、水で溶いただしの素、砂糖、しょうゆ、みりん、塩を混ぜる。','泡立てないよう混ぜる'), (2,'焼く','卵焼き器にサラダ油を薄くひいて熱し、卵液の4分の1を流して半熟のうちに手前に巻く。',null), (3,'巻き重ねる','空いたところに油をひき、卵液を流して巻いた卵の下にも流し込み、繰り返して層を作る。',null), (4,'仕上げ','巻きすで形を整えて少し置き、食べやすく切る。',null)) as v(step_number, title, description, tips);

-- 23. 茶碗蒸し
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '茶碗蒸し', '具材の旨みが広がる、なめらかな蒸し卵です。', 30, 2, 'japanese', 'master', 'ちゃわんむし', 'side', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = '茶碗蒸し')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('卵','個',2::numeric,null), ('鶏もも肉','g',60::numeric,null), ('えび','尾',4::numeric,null), ('しいたけ','枚',2::numeric,null), ('かまぼこ','枚',4::numeric,null), ('銀杏','個',6::numeric,null), ('みつば',null,null::numeric,'適量'), ('だしの素','小さじ',1::numeric,null), ('しょうゆ','小さじ',1::numeric,null), ('みりん','小さじ',1::numeric,null), ('塩','小さじ',0.5::numeric,null), ('酒','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','鶏肉は小さく切り酒をまぶし、えびは殻と背わたを取り、しいたけは薄切りにする。',null), (2,'卵液を作る','卵を溶いてだしの素を溶かした水300ml、しょうゆ、みりん、塩を加え、泡立てないよう混ぜてこす。','こすと舌触りがなめらかになる'), (3,'蒸す','器に具材を入れ卵液を注ぎ、蒸気の上がった蒸し器で弱火で12〜15分蒸す。','強火だとすが立つので弱火を保つ'), (4,'仕上げ','表面が固まって竹串に透明な汁が出たら、みつばをのせて供する。',null)) as v(step_number, title, description, tips);

-- 24. 小松菜のお浸し
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '小松菜のお浸し', '小松菜の青い香りとだしの旨みを味わう副菜です。', 10, 2, 'japanese', 'master', 'こまつなのおひたし', 'side', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '小松菜のお浸し')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('小松菜','g',200::numeric,null), ('かつお節',null,null::numeric,'適量'), ('しょうゆ','大さじ',1::numeric,null), ('みりん','小さじ',1::numeric,null), ('だしの素','小さじ',0.5::numeric,null), ('塩','小さじ',0.5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'茹でる','小松菜は根元を洗い、塩を入れた湯で茎から入れて1分ほど茹で、冷水に取る。',null), (2,'切る','水気をしっかり絞り、4cm長さに切って器に盛る。','絞りが甘いと味がぼやける'), (3,'和える','だしの素を溶かした水大さじ2にしょうゆとみりんを合わせ、食べる直前にかけてかつお節をのせる。',null)) as v(step_number, title, description, tips);

-- 25. ナスとピーマンの揚げ浸し
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ナスとピーマンの揚げ浸し', '揚げた野菜にだしが染みる、冷やしてもおいしい一品です。', 20, 2, 'japanese', 'master', 'なすとぴーまんのあげびたし', 'side', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'ナスとピーマンの揚げ浸し')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('なす','本',3::numeric,null), ('ピーマン','個',3::numeric,null), ('サラダ油',null,null::numeric,'適量'), ('めんつゆ','大さじ',4::numeric,null), ('しょうが','g',10::numeric,null), ('かつお節',null,null::numeric,'適量'), ('唐辛子','本',0.5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'切る','なすは縦半分に切って皮に切り目を入れ、ピーマンは種を取り大きめに切る。',null), (2,'揚げる','180℃の油でなすを皮目から揚げ、ピーマンもさっと揚げて油を切る。','なすは色よく揚げると仕上がりがきれい'), (3,'浸す','めんつゆを水120mlで薄め、すりおろしたしょうがと唐辛子を加えて揚げた野菜を浸す。',null), (4,'仕上げ','10分以上置いて味をなじませ、かつお節をのせる。','冷蔵庫で冷やすと味がよく染みる')) as v(step_number, title, description, tips);

-- 26. 卯の花の煮物
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '卯の花の煮物', 'おからに野菜の旨みを吸わせた、ほっとする煮物です。', 25, 2, 'japanese', 'master', 'うのはなのにもの', 'side', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '卯の花の煮物')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('おから','g',150::numeric,null), ('にんじん','本',0.5::numeric,null), ('ごぼう','本',0.5::numeric,null), ('油揚げ','枚',1::numeric,null), ('しいたけ','枚',2::numeric,null), ('小ねぎ','本',2::numeric,null), ('サラダ油','大さじ',1::numeric,null), ('だしの素','小さじ',1::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('砂糖','大さじ',1.5::numeric,null), ('みりん','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','にんじんとごぼうは細切り、油揚げとしいたけも細切りにし、小ねぎは小口切りにする。',null), (2,'炒める','油でごぼう、にんじん、しいたけ、油揚げの順に炒める。',null), (3,'煮る','だしの素を溶かした水250mlと調味料を加え、沸いたらおからを入れて混ぜながら煮る。','おからは焦げやすいので混ぜ続ける'), (4,'仕上げ','水分がほどよく飛んでしっとりしたら小ねぎを加えて火を止める。',null)) as v(step_number, title, description, tips);

-- 27. ふろふき大根
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ふろふき大根', 'とろりと煮た大根に甘い味噌をかけた冬の定番です。', 50, 2, 'japanese', 'master', 'ふろふきだいこん', 'side', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'ふろふき大根')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('大根','g',400::numeric,null), ('だしの素','小さじ',1::numeric,null), ('味噌','大さじ',3::numeric,null), ('砂糖','大さじ',1.5::numeric,null), ('みりん','大さじ',1::numeric,null), ('酒','大さじ',1::numeric,null), ('ゆず',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','大根は3cm厚さの輪切りにして皮を厚めにむき、片面に十字の切り目を入れる。','面取りすると煮崩れしにくい'), (2,'煮る','だしの素を溶かした水に大根を入れ、落としぶたをして弱火で35分ほど柔らかく煮る。',null), (3,'味噌を作る','味噌、砂糖、みりん、酒を小鍋で練りながら弱火で温め、とろみをつける。','焦がさないよう絶えず混ぜる'), (4,'仕上げ','大根を器に盛って味噌をかけ、ゆずの皮を散らす。',null)) as v(step_number, title, description, tips);

-- 28. ハンバーグ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ハンバーグ', 'ふっくら焼き上げる、家庭の定番ハンバーグです。', 35, 2, 'western', 'master', 'はんばーぐ', 'main', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = 'ハンバーグ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('合いびき肉','g',300::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('パン粉','大さじ',4::numeric,null), ('牛乳','大さじ',3::numeric,null), ('卵','個',1::numeric,null), ('塩','小さじ',0.5::numeric,null), ('こしょう',null,null::numeric,'適量'), ('ナツメグ',null,null::numeric,'適量'), ('サラダ油','大さじ',1::numeric,null), ('ケチャップ','大さじ',3::numeric,null), ('中濃ソース','大さじ',3::numeric,null), ('バター','g',10::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'玉ねぎを炒める','みじん切りの玉ねぎを油でしんなりするまで炒め、粗熱を取る。',null), (2,'こねる','肉に塩を加えて粘りが出るまでこね、牛乳に浸したパン粉、卵、玉ねぎ、こしょう、ナツメグを混ぜる。','肉は冷たいままこねると肉汁が逃げにくい'), (3,'成形して焼く','2等分して小判形にし、中央を軽くくぼませて両面に焼き色をつける。',null), (4,'蒸し焼き','ふたをして弱火で8分蒸し焼きにし、竹串に透明な肉汁が出たら取り出す。',null), (5,'ソース','同じフライパンにケチャップ、中濃ソース、バターを入れて煮立て、ハンバーグにかける。',null)) as v(step_number, title, description, tips);

-- 29. オムライス
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'オムライス', 'ケチャップライスをふんわり卵で包んだ定番です。', 25, 2, 'western', 'master', 'おむらいす', 'don', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = 'オムライス')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('米','カップ',1.5::numeric,null), ('鶏もも肉','g',150::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('にんじん','本',0.5::numeric,null), ('ピーマン','個',1::numeric,null), ('ケチャップ','大さじ',5::numeric,null), ('バター','g',20::numeric,null), ('卵','個',4::numeric,null), ('牛乳','大さじ',2::numeric,null), ('塩','小さじ',0.5::numeric,null), ('こしょう',null,null::numeric,'適量'), ('サラダ油','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'具材を切る','鶏肉と野菜は1cm角に切り、米は炊いておく。',null), (2,'ライスを炒める','バターで鶏肉と野菜を炒め、ごはんとケチャップ4大さじを加えて塩こしょうで味を調える。','ケチャップを先に炒めると酸味がまろやかになる'), (3,'卵を焼く','卵2個に牛乳大さじ1と塩少々を混ぜ、油を熱したフライパンで半熟に焼く。',null), (4,'包む','卵の中央にライス半量をのせて包み、器に返して残りのケチャップをかける。もう1人分も同様に作る。',null)) as v(step_number, title, description, tips);

-- 30. マカロニグラタン
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'マカロニグラタン', '鶏肉と野菜入りの、とろりと濃厚なグラタンです。', 40, 2, 'western', 'master', 'まかろにぐらたん', 'main', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = 'マカロニグラタン')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('マカロニ','g',80::numeric,null), ('鶏もも肉','g',150::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('マッシュルーム','個',4::numeric,null), ('ブロッコリー','g',80::numeric,null), ('バター','g',30::numeric,null), ('薄力粉','大さじ',3::numeric,null), ('牛乳','ml',400::numeric,null), ('コンソメ','小さじ',1::numeric,null), ('ピザ用チーズ','g',60::numeric,null), ('粉チーズ','大さじ',1::numeric,null), ('パン粉','大さじ',1::numeric,null), ('塩','小さじ',0.5::numeric,null), ('こしょう',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'茹でる','マカロニは表示より1分短く茹で、ブロッコリーは小房に分けてさっと茹でる。',null), (2,'具材を炒める','バターで薄切りの玉ねぎ、鶏肉、マッシュルームを炒める。',null), (3,'ソースを作る','薄力粉を加えて炒め、牛乳を少しずつ加えてのばし、コンソメと塩こしょうで味を調える。','牛乳は数回に分けるとダマになりにくい'), (4,'焼く','マカロニとブロッコリーを混ぜて耐熱皿に入れ、チーズとパン粉をのせて200℃のオーブンで12分焼く。',null)) as v(step_number, title, description, tips);

-- 31. クリームシチューオムライス
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'クリームシチューオムライス', 'オムライスにクリームシチューをたっぷりかけた一皿です。', 40, 2, 'western', 'master', 'くりーむしちゅーおむらいす', 'don', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = 'クリームシチューオムライス')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('米','カップ',1.5::numeric,null), ('卵','個',4::numeric,null), ('鶏もも肉','g',200::numeric,null), ('玉ねぎ','個',1::numeric,null), ('にんじん','本',0.5::numeric,null), ('じゃがいも','個',1::numeric,null), ('ブロッコリー','g',80::numeric,null), ('クリームシチュールー','g',40::numeric,null), ('牛乳','ml',200::numeric,null), ('バター','g',20::numeric,null), ('ケチャップ','大さじ',2::numeric,null), ('サラダ油','大さじ',1::numeric,null), ('塩','小さじ',0.5::numeric,null), ('こしょう',null,null::numeric,'適量'), ('パセリ',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'シチューを作る','バターで鶏肉と野菜を炒め、水300mlを加えて柔らかく煮てからルーを溶かし、牛乳を加えてとろみをつける。',null), (2,'ライスを用意','炊いたごはんにケチャップと塩こしょうを混ぜ、器に山形に盛る。',null), (3,'卵をのせる','卵2個ずつを半熟のオムレツ状に焼き、ライスの上にのせる。','卵は焼きすぎないのがふんわりの秘訣'), (4,'仕上げ','熱いシチューを周りに注ぎ、茹でたブロッコリーとパセリを添える。',null)) as v(step_number, title, description, tips);

-- 32. ビーフシチューオンライスグラタン
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ビーフシチューオンライスグラタン', 'ビーフシチューとごはんにチーズをのせて焼いた贅沢な一品です。', 60, 2, 'western', 'master', 'びーふしちゅーおんらいすぐらたん', 'main', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = 'ビーフシチューオンライスグラタン')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('米','カップ',1.5::numeric,null), ('牛肉','g',200::numeric,null), ('玉ねぎ','個',1::numeric,null), ('にんじん','本',0.5::numeric,null), ('じゃがいも','個',1::numeric,null), ('マッシュルーム','個',4::numeric,null), ('ビーフシチュールー','g',50::numeric,null), ('赤ワイン','ml',50::numeric,null), ('バター','g',20::numeric,null), ('サラダ油','大さじ',1::numeric,null), ('ピザ用チーズ','g',60::numeric,null), ('パン粉','大さじ',1::numeric,null), ('パセリ',null,null::numeric,'適量'), ('塩','小さじ',0.5::numeric,null), ('こしょう',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'肉と野菜を炒める','牛肉に塩こしょうし、油とバターで焼き色をつけ、野菜を加えて炒める。',null), (2,'煮込む','赤ワインと水400mlを加えて弱火で30分煮込み、ルーを溶かしてさらに10分煮る。',null), (3,'盛る','耐熱皿にごはんを敷き、シチューをかけてチーズとパン粉をのせる。','ごはんは薄く広げると焼き目がつきやすい'), (4,'焼く','200℃のオーブンで10分焼き、チーズが溶けて色づいたらパセリを散らす。',null)) as v(step_number, title, description, tips);

-- 33. ナポリタン
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ナポリタン', 'ケチャップの甘酸っぱさが懐かしい喫茶店風パスタです。', 20, 2, 'western', 'master', 'なぽりたん', 'noodle', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'ナポリタン')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('パスタ','g',200::numeric,null), ('ウインナー','本',4::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('ピーマン','個',2::numeric,null), ('マッシュルーム','個',4::numeric,null), ('ケチャップ','大さじ',6::numeric,null), ('バター','g',15::numeric,null), ('オリーブオイル','大さじ',1::numeric,null), ('粉チーズ',null,null::numeric,'適量'), ('塩','小さじ',0.5::numeric,null), ('こしょう',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','ウインナーは斜め切り、玉ねぎとピーマンは細切り、マッシュルームは薄切りにする。',null), (2,'炒める','オリーブオイルで具材を炒め、ケチャップを加えて少し煮詰める。','ケチャップを炒めるとコクが出る'), (3,'合わせる','塩を入れた湯で茹でたパスタを加え、バターと茹で汁大さじ2で全体をなじませる。',null), (4,'仕上げ','塩こしょうで調えて器に盛り、粉チーズをかける。',null)) as v(step_number, title, description, tips);

-- 34. ミートドリア
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ミートドリア', 'ミートソースとホワイトソースを重ねて焼くドリアです。', 45, 2, 'western', 'master', 'みーとどりあ', 'main', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = 'ミートドリア')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('米','カップ',1.5::numeric,null), ('合いびき肉','g',200::numeric,null), ('玉ねぎ','個',1::numeric,null), ('トマト缶','g',200::numeric,null), ('にんにく','片',1::numeric,null), ('ケチャップ','大さじ',2::numeric,null), ('コンソメ','小さじ',1::numeric,null), ('オリーブオイル','大さじ',1::numeric,null), ('バター','g',30::numeric,null), ('薄力粉','大さじ',3::numeric,null), ('牛乳','ml',300::numeric,null), ('ピザ用チーズ','g',60::numeric,null), ('パン粉','大さじ',1::numeric,null), ('パセリ',null,null::numeric,'適量'), ('塩','小さじ',0.5::numeric,null), ('こしょう',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'ミートソース','にんにくと玉ねぎ半量を炒め、ひき肉を加えて炒め、トマト缶、ケチャップ、コンソメで15分煮詰める。',null), (2,'ホワイトソース','バターで残りの玉ねぎを炒め、薄力粉を加え、牛乳を少しずつ加えてとろみをつける。',null), (3,'重ねる','耐熱皿にごはん、ミートソース、ホワイトソースの順に重ね、チーズとパン粉をのせる。',null), (4,'焼く','200℃のオーブンで12分焼き、パセリを散らす。','表面に焼き色がつくまで焼くと香ばしい')) as v(step_number, title, description, tips);

-- 35. ペペロンチーノ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ペペロンチーノ', 'にんにくと唐辛子の香りを楽しむシンプルなパスタです。', 15, 2, 'western', 'master', 'ぺぺろんちーの', 'noodle', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'ペペロンチーノ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('パスタ','g',200::numeric,null), ('にんにく','片',2::numeric,null), ('唐辛子','本',1::numeric,null), ('オリーブオイル','大さじ',3::numeric,null), ('パセリ',null,null::numeric,'適量'), ('塩','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'香りを出す','薄切りのにんにくと輪切りの唐辛子をオリーブオイルで弱火でじっくり炒める。','にんにくは焦がさず淡いきつね色に'), (2,'茹でる','塩を入れた湯でパスタを表示時間どおり茹でる。',null), (3,'乳化させる','茹で汁お玉1杯をフライパンに加えて混ぜ、パスタを入れて手早く和える。','油と茹で汁を混ぜるとソースが麺に絡む'), (4,'仕上げ','塩で調えて器に盛り、刻んだパセリを散らす。',null)) as v(step_number, title, description, tips);

-- 36. カルボナーラ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'カルボナーラ', '卵とチーズのコクが絡む濃厚パスタです。', 20, 2, 'western', 'master', 'かるぼなーら', 'noodle', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = 'カルボナーラ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('パスタ','g',200::numeric,null), ('ベーコン','g',80::numeric,null), ('卵','個',2::numeric,null), ('粉チーズ','大さじ',4::numeric,null), ('生クリーム','ml',100::numeric,null), ('にんにく','片',1::numeric,null), ('オリーブオイル','大さじ',1::numeric,null), ('こしょう',null,null::numeric,'適量'), ('塩','小さじ',0.5::numeric,null), ('パセリ',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'卵液を作る','卵、粉チーズ、生クリーム、こしょうを混ぜておく。',null), (2,'ベーコンを炒める','にんにくと短冊切りのベーコンをオリーブオイルでカリッと炒め、火を止める。',null), (3,'合わせる','茹でたパスタと茹で汁大さじ2を加え、少し冷ましてから卵液を注いで手早く混ぜる。','熱すぎると卵が固まるので火から下ろして混ぜる'), (4,'仕上げ','とろりと絡んだら器に盛り、こしょうとパセリをかける。',null)) as v(step_number, title, description, tips);

-- 37. ハヤシライス
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ハヤシライス', '牛肉と玉ねぎの甘みが溶け込んだ洋食の定番です。', 40, 2, 'western', 'master', 'はやしらいす', 'don', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'ハヤシライス')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('米','カップ',1.5::numeric,null), ('牛切り落とし','g',250::numeric,null), ('玉ねぎ','個',1.5::numeric,null), ('マッシュルーム','個',6::numeric,null), ('トマト缶','g',200::numeric,null), ('デミグラスソース','g',200::numeric,null), ('ケチャップ','大さじ',2::numeric,null), ('中濃ソース','大さじ',1::numeric,null), ('赤ワイン','ml',50::numeric,null), ('バター','g',20::numeric,null), ('薄力粉','大さじ',1::numeric,null), ('コンソメ','小さじ',1::numeric,null), ('砂糖','小さじ',1::numeric,null), ('生クリーム','大さじ',2::numeric,null), ('塩','小さじ',0.5::numeric,null), ('こしょう',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'炒める','バターで薄切りの玉ねぎを甘く炒め、牛肉とマッシュルームを加えて炒める。','玉ねぎをよく炒めると甘みが増す'), (2,'煮込む','薄力粉をまぶし、赤ワイン、トマト缶、水200ml、コンソメを加えて15分煮る。',null), (3,'味を調える','デミグラスソース、ケチャップ、中濃ソース、砂糖を加えて10分煮て塩こしょうで調える。',null), (4,'仕上げ','ごはんにかけ、生クリームを回しかける。',null)) as v(step_number, title, description, tips);

-- 38. ミネストローネ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ミネストローネ', '野菜たっぷりのトマト味スープです。', 35, 2, 'western', 'master', 'みねすとろーね', 'soup', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'ミネストローネ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('トマト缶','g',400::numeric,null), ('キャベツ','g',150::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('にんじん','本',0.5::numeric,null), ('じゃがいも','個',1::numeric,null), ('セロリ','本',0.5::numeric,null), ('ベーコン','g',40::numeric,null), ('にんにく','片',1::numeric,null), ('オリーブオイル','大さじ',1::numeric,null), ('コンソメ','小さじ',2::numeric,null), ('大豆の水煮','g',100::numeric,null), ('塩','小さじ',0.5::numeric,null), ('こしょう',null,null::numeric,'適量'), ('パセリ',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'切る','野菜とベーコンは1cm角に切り、にんにくはみじん切りにする。',null), (2,'炒める','オリーブオイルでにんにくとベーコンを炒め、野菜を加えて油をなじませる。',null), (3,'煮る','トマト缶と水400ml、コンソメを加えて20分煮込み、大豆の水煮を加えてさらに5分煮る。',null), (4,'仕上げ','塩こしょうで調えて器に盛り、パセリを散らす。','翌日は味がなじんでさらにおいしい')) as v(step_number, title, description, tips);

-- 39. ポトフ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ポトフ', '野菜とソーセージをコンソメで煮た温まるスープです。', 40, 2, 'western', 'master', 'ぽとふ', 'soup', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'ポトフ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('ソーセージ','本',4::numeric,null), ('キャベツ','g',200::numeric,null), ('じゃがいも','個',2::numeric,null), ('にんじん','本',1::numeric,null), ('玉ねぎ','個',1::numeric,null), ('コンソメ','小さじ',2::numeric,null), ('粒マスタード',null,null::numeric,'適量'), ('塩','小さじ',0.5::numeric,null), ('こしょう',null,null::numeric,'適量'), ('パセリ',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'切る','キャベツはくし形、じゃがいもとにんじんは大きめ、玉ねぎはくし形に切る。','大きく切ると煮崩れしにくい'), (2,'煮る','鍋に野菜と水800ml、コンソメを入れて沸かし、アクを取りながら25分煮る。',null), (3,'ソーセージを加える','ソーセージを加えて5分温め、塩こしょうで調える。',null), (4,'仕上げ','器に盛ってパセリを散らし、粒マスタードを添える。',null)) as v(step_number, title, description, tips);

-- 40. ロールキャベツ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ロールキャベツ', 'キャベツで肉だねを包んでトマト味で煮込みます。', 50, 2, 'western', 'master', 'ろーるきゃべつ', 'main', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = 'ロールキャベツ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('キャベツ','枚',4::numeric,null), ('合いびき肉','g',250::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('パン粉','大さじ',4::numeric,null), ('牛乳','大さじ',3::numeric,null), ('卵','個',1::numeric,null), ('トマト缶','g',200::numeric,null), ('コンソメ','小さじ',1::numeric,null), ('ケチャップ','大さじ',2::numeric,null), ('バター','g',10::numeric,null), ('塩','小さじ',0.5::numeric,null), ('こしょう',null,null::numeric,'適量'), ('ナツメグ',null,null::numeric,'適量'), ('パセリ',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'キャベツを茹でる','キャベツの葉をさっと茹でて芯の厚い部分をそぎ、柔らかくする。',null), (2,'肉だねを作る','ひき肉に塩を加えてこね、みじん切りの玉ねぎ、牛乳に浸したパン粉、卵、こしょう、ナツメグを混ぜる。',null), (3,'包む','肉だねを4等分してキャベツで包み、巻き終わりを下にして鍋に並べる。','きつく巻くと煮崩れしにくい'), (4,'煮込む','トマト缶、水300ml、コンソメ、ケチャップ、バターを加えて落としぶたをし、弱火で30分煮る。',null), (5,'仕上げ','塩こしょうで調えて器に盛り、パセリを散らす。',null)) as v(step_number, title, description, tips);

-- 41. エビのポテトコロッケ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'エビのポテトコロッケ', 'えびのぷりっとした食感が楽しいコロッケです。', 45, 2, 'western', 'master', 'えびのぽてところっけ', 'main', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = 'エビのポテトコロッケ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('えび','g',150::numeric,null), ('じゃがいも','個',3::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('バター','g',15::numeric,null), ('牛乳','大さじ',2::numeric,null), ('塩','小さじ',0.5::numeric,null), ('こしょう',null,null::numeric,'適量'), ('薄力粉','大さじ',3::numeric,null), ('卵','個',1::numeric,null), ('パン粉','カップ',1::numeric,null), ('サラダ油',null,null::numeric,'適量'), ('中濃ソース',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'じゃがいもを茹でる','じゃがいもは皮付きのまま柔らかく茹で、熱いうちに皮をむいてつぶす。',null), (2,'具材を混ぜる','バターでみじん切りの玉ねぎと粗く刻んだえびを炒め、じゃがいもに牛乳とともに混ぜて塩こしょうで調える。',null), (3,'成形する','粗熱を取り、4等分の小判形にして薄力粉、卵、パン粉の順に衣をつける。','衣はしっかり押さえると剥がれにくい'), (4,'揚げる','180℃の油できつね色になるまで揚げ、油を切ってソースを添える。',null)) as v(step_number, title, description, tips);

-- 42. ポテトサラダ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ポテトサラダ', 'ほくほくのじゃがいもに野菜とハムを合わせた定番サラダです。', 25, 2, 'western', 'master', 'ぽてとさらだ', 'salad', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'ポテトサラダ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('じゃがいも','個',3::numeric,null), ('にんじん','本',0.5::numeric,null), ('きゅうり','本',1::numeric,null), ('ハム','枚',4::numeric,null), ('卵','個',1::numeric,null), ('マヨネーズ','大さじ',4::numeric,null), ('酢','小さじ',1::numeric,null), ('砂糖','小さじ',0.5::numeric,null), ('からし','小さじ',0.5::numeric,null), ('塩','小さじ',0.5::numeric,null), ('こしょう',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'茹でる','じゃがいもは柔らかく茹でて熱いうちにつぶし、酢と砂糖を混ぜて下味をつける。','熱いうちに下味をつけると味が入る'), (2,'具材を用意','にんじんは薄切りにして茹で、きゅうりは塩もみして絞り、ハムは短冊切り、卵は固茹でにして刻む。',null), (3,'和える','粗熱が取れたじゃがいもに具材、マヨネーズ、からしを加えて混ぜ、塩こしょうで調える。',null), (4,'仕上げ','冷蔵庫で少し冷やして味をなじませる。',null)) as v(step_number, title, description, tips);

-- 43. 麻婆豆腐
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '麻婆豆腐', '豆板醤と花椒が効いた、ごはんが進む辛旨い一品です。', 20, 2, 'chinese', 'master', 'まーぼーどうふ', 'main', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '麻婆豆腐')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('木綿豆腐','丁',1::numeric,null), ('豚ひき肉','g',150::numeric,null), ('長ねぎ','本',1::numeric,null), ('にんにく','片',1::numeric,null), ('しょうが','g',10::numeric,null), ('豆板醤','大さじ',1::numeric,null), ('甜麺醤','大さじ',1::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('酒','大さじ',1::numeric,null), ('砂糖','小さじ',1::numeric,null), ('鶏がらスープの素','小さじ',1::numeric,null), ('片栗粉','大さじ',1::numeric,null), ('サラダ油','大さじ',1::numeric,null), ('ごま油','小さじ',1::numeric,null), ('ラー油',null,null::numeric,'適量'), ('花椒',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','豆腐は2cm角に切ってさっと茹で、長ねぎはみじん切り、にんにくとしょうがもみじん切りにする。','豆腐を茹でると崩れにくくなる'), (2,'炒める','油でにんにく、しょうが、豆板醤を炒めて香りを出し、ひき肉を加えて色が変わるまで炒める。',null), (3,'煮る','水200ml、鶏がらスープの素、甜麺醤、しょうゆ、酒、砂糖を加え、豆腐と長ねぎを入れて3分煮る。',null), (4,'仕上げ','水溶き片栗粉でとろみをつけ、ごま油とラー油を回しかけて花椒をふる。',null)) as v(step_number, title, description, tips);

-- 44. 焼き餃子
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '焼き餃子', '皮はパリッと、餡はジューシーな手作り餃子です。', 40, 2, 'chinese', 'master', 'やきぎょうざ', 'main', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = '焼き餃子')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('餃子の皮','枚',20::numeric,null), ('豚ひき肉','g',200::numeric,null), ('キャベツ','g',200::numeric,null), ('ニラ','束',0.5::numeric,null), ('にんにく','片',1::numeric,null), ('しょうが','g',10::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('酒','大さじ',1::numeric,null), ('ごま油','大さじ',1::numeric,null), ('塩','小さじ',0.5::numeric,null), ('こしょう',null,null::numeric,'適量'), ('片栗粉','大さじ',1::numeric,null), ('サラダ油','大さじ',1::numeric,null), ('酢',null,null::numeric,'適量'), ('ラー油',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'餡を作る','キャベツとニラはみじん切りにして塩をふり、水気を絞る。ひき肉に調味料を加えてこね、野菜と片栗粉を混ぜる。','野菜の水気を絞ると皮が破れにくい'), (2,'包む','皮の中央に餡をのせ、縁に水をつけてひだを寄せながら包む。',null), (3,'焼く','油を熱したフライパンに並べて焼き色をつけ、水100mlを加えてふたをし、中火で5分蒸し焼きにする。',null), (4,'仕上げ','ふたを取り水分を飛ばしてパリッと焼き上げ、酢じょうゆとラー油を添える。',null)) as v(step_number, title, description, tips);

-- 45. 回鍋肉
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '回鍋肉', '甜麺醤のコクと豆板醤の辛みでごはんが進む豚肉とキャベツの炒め物。', 20, 2, 'chinese', 'master', 'ほいこーろー', 'main', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '回鍋肉')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('豚バラ肉','g',200::numeric,null), ('キャベツ','g',250::numeric,null), ('ピーマン','個',2::numeric,null), ('長ねぎ','本',0.5::numeric,null), ('にんにく','片',1::numeric,null), ('甜麺醤','大さじ',1.5::numeric,null), ('豆板醤','小さじ',1::numeric,null), ('しょうゆ','小さじ',1::numeric,null), ('砂糖','小さじ',1::numeric,null), ('酒','大さじ',1::numeric,null), ('サラダ油','大さじ',1::numeric,null), ('ごま油','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','豚肉は食べやすい大きさに切り、キャベツはざく切り、ピーマンは乱切り、長ねぎは斜め切りにする。にんにくはみじん切りにし、調味料を混ぜ合わせておく。',null), (2,'野菜を炒める','フライパンにサラダ油半量を熱し、キャベツとピーマンを強火でさっと炒めて一度取り出す。','炒めすぎず、歯ごたえを残すと仕上がりがよいです。'), (3,'肉を炒める','残りの油でにんにくと豚肉を炒め、肉の色が変わったら長ねぎを加える。',null), (4,'合わせる','野菜を戻し入れ、合わせ調味料を加えて全体に絡めるように炒め、ごま油を回しかけて仕上げる。',null)) as v(step_number, title, description, tips);

-- 46. 八宝菜
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '八宝菜', '肉と魚介、野菜をとろみのある塩味のあんでまとめた具だくさんの一皿。', 30, 2, 'chinese', 'master', 'はっぽうさい', 'main', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = '八宝菜')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('豚こま切れ肉','g',120::numeric,null), ('えび','g',100::numeric,null), ('いか','g',80::numeric,null), ('白菜','g',250::numeric,null), ('にんじん','本',0.5::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('しいたけ','個',3::numeric,null), ('きくらげ','g',5::numeric,'乾燥'), ('うずら卵','個',6::numeric,'ゆでたもの'), ('しょうが','片',1::numeric,null), ('鶏がらスープの素','小さじ',1::numeric,null), ('酒','大さじ',1::numeric,null), ('しょうゆ','小さじ',1::numeric,null), ('塩','小さじ',0.5::numeric,null), ('こしょう',null,null::numeric,'適量'), ('片栗粉','大さじ',1.5::numeric,'同量の水で溶く'), ('サラダ油','大さじ',1::numeric,null), ('ごま油','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','きくらげは水で戻して一口大にちぎる。白菜はざく切り、にんじんは短冊切り、玉ねぎはくし形、しいたけは薄切りにする。えびは背わたを取り、いかは食べやすく切る。',null), (2,'炒める','フライパンにサラダ油としょうがのみじん切りを熱し、豚肉、えび、いかを炒めて一度取り出す。',null), (3,'野菜を煮る','同じフライパンでにんじん、玉ねぎ、白菜の芯、しいたけ、きくらげを炒め、水と調味料を加えて煮る。白菜の葉とうずら卵を加え、しんなりするまで火を通す。',null), (4,'とろみをつける','肉と魚介を戻し、水溶き片栗粉を少しずつ加えてとろみをつける。ごま油を加えて香りを出し、器に盛る。','片栗粉は火を弱めてから加えるとダマになりにくいです。')) as v(step_number, title, description, tips);

-- 47. 青椒肉絲
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '青椒肉絲', '細切りの牛肉とピーマンをオイスターソースで炒めた中華の定番。', 25, 2, 'chinese', 'master', 'ちんじゃおろーすー', 'main', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = '青椒肉絲')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('牛肉','g',200::numeric,null), ('ピーマン','個',3::numeric,null), ('たけのこ','g',80::numeric,'水煮'), ('しょうゆ','大さじ',1::numeric,null), ('酒','大さじ',1::numeric,null), ('片栗粉','大さじ',1::numeric,null), ('オイスターソース','大さじ',1::numeric,null), ('砂糖','小さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('こしょう',null,null::numeric,'適量'), ('サラダ油','大さじ',1.5::numeric,null), ('ごま油','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','牛肉、ピーマン、たけのこを細切りにする。牛肉にしょうゆ半量、酒、片栗粉をもみ込み、10分ほど置く。',null), (2,'肉を炒める','フライパンにサラダ油大さじ1を熱し、牛肉をほぐしながら炒めて色が変わったら取り出す。','肉を先に炒めると柔らかく仕上がります。'), (3,'野菜を炒める','残りの油でたけのことピーマンを強火でさっと炒め、塩とこしょうで下味をつける。',null), (4,'合わせる','牛肉を戻し、オイスターソース、残りのしょうゆ、砂糖を加えて手早く炒め合わせ、ごま油を回しかける。',null)) as v(step_number, title, description, tips);

-- 48. 酢豚
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '酢豚', '揚げた豚肉と野菜を甘酸っぱいあんで絡めた、彩りのよい一皿。', 35, 2, 'chinese', 'master', 'すぶた', 'main', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = '酢豚')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('豚もも肉','g',250::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('ピーマン','個',2::numeric,null), ('にんじん','本',0.5::numeric,null), ('しいたけ','個',3::numeric,null), ('卵','個',0.5::numeric,null), ('片栗粉','大さじ',3::numeric,null), ('ケチャップ','大さじ',3::numeric,null), ('酢','大さじ',2::numeric,null), ('砂糖','大さじ',2::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('酒','大さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('こしょう',null,null::numeric,'適量'), ('サラダ油',null,null::numeric,'揚げ油適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','豚肉は一口大に切り、塩、こしょう、酒をもみ込み、溶き卵と片栗粉をまぶす。野菜は食べやすい大きさに切る。あんの調味料と水を混ぜておく。',null), (2,'揚げる','170度ほどの油で豚肉を揚げ、表面がカリッとしたら取り出して油を切る。','二度揚げすると衣の食感がよくなります。'), (3,'野菜を炒める','フライパンに油少々を熱し、にんじん、玉ねぎ、しいたけ、ピーマンの順に炒める。',null), (4,'あんを絡める','合わせ調味料を加えて煮立たせ、とろみがついたら豚肉を戻して全体に絡める。',null)) as v(step_number, title, description, tips);

-- 49. エビチリ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'エビチリ', 'ぷりっとしたえびをピリ辛のチリソースで絡めた人気の中華料理。', 25, 2, 'chinese', 'master', 'えびちり', 'main', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = 'エビチリ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('えび','g',220::numeric,null), ('長ねぎ','本',0.5::numeric,null), ('にんにく','片',1::numeric,null), ('しょうが','片',1::numeric,null), ('卵','個',1::numeric,null), ('片栗粉','大さじ',2::numeric,null), ('豆板醤','小さじ',1::numeric,null), ('ケチャップ','大さじ',3::numeric,null), ('砂糖','大さじ',1::numeric,null), ('酒','大さじ',1::numeric,null), ('酢','小さじ',1::numeric,null), ('鶏がらスープの素','小さじ',0.5::numeric,null), ('塩',null,null::numeric,'適量'), ('こしょう',null,null::numeric,'適量'), ('サラダ油','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','えびは殻と背わたを取り、塩と片栗粉少々でもんで洗い、水気を拭く。塩、こしょう、溶き卵半量、片栗粉をまぶす。長ねぎ、にんにく、しょうがはみじん切りにする。',null), (2,'えびを焼く','フライパンにサラダ油を熱し、えびを両面さっと焼いて取り出す。','火を通しすぎないことがぷりっと仕上げるコツです。'), (3,'ソースを作る','同じフライパンでにんにく、しょうが、豆板醤を炒め、香りが出たらケチャップ、水、砂糖、酒、酢、鶏がらスープの素を加えて煮立たせる。',null), (4,'仕上げる','えびと長ねぎを戻してソースを絡め、残りの溶き卵を回し入れてふんわりと固める。',null)) as v(step_number, title, description, tips);

-- 50. チャーハン
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'チャーハン', '焼き豚と卵のうまみが効いた、パラッと仕上げる基本の炒めごはん。', 15, 2, 'chinese', 'master', 'ちゃーはん', 'don', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'チャーハン')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('米','g',240::numeric,'炊いたごはんとして使う'), ('焼き豚','g',80::numeric,null), ('卵','個',2::numeric,null), ('長ねぎ','本',0.5::numeric,null), ('グリーンピース','g',30::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('鶏がらスープの素','小さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('こしょう',null,null::numeric,'適量'), ('サラダ油','大さじ',1.5::numeric,null), ('ごま油','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','米は少し固めに炊いて温かくしておく。焼き豚は小さく切り、長ねぎはみじん切りにし、卵は溶いておく。',null), (2,'卵を炒める','フライパンにサラダ油を熱して溶き卵を流し入れ、半熟のうちにごはんを加えてほぐしながら炒める。','卵とごはんを手早く合わせるとパラッとします。'), (3,'具を加える','焼き豚、長ねぎ、グリーンピースを加え、鶏がらスープの素、塩、こしょうで味を調える。',null), (4,'仕上げる','鍋肌からしょうゆを回し入れて香ばしく炒め、ごま油を加えて器に盛る。',null)) as v(step_number, title, description, tips);

-- 51. 油淋鶏
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '油淋鶏', 'カリッと揚げた鶏肉に香味だれをかけた、さっぱり食べられる一皿。', 30, 2, 'chinese', 'master', 'ゆーりんちー', 'main', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = '油淋鶏')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('鶏もも肉','g',350::numeric,null), ('長ねぎ','本',0.5::numeric,null), ('レタス','枚',2::numeric,null), ('片栗粉','大さじ',3::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('酢','大さじ',1.5::numeric,null), ('砂糖','大さじ',1::numeric,null), ('ごま油','小さじ',1::numeric,null), ('しょうが','片',1::numeric,'すりおろす'), ('にんにく','片',0.5::numeric,'すりおろす'), ('唐辛子','本',0.5::numeric,'輪切り'), ('酒','大さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('こしょう',null,null::numeric,'適量'), ('サラダ油',null,null::numeric,'揚げ油適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'たれを作る','長ねぎをみじん切りにし、しょうゆ、酢、砂糖、ごま油、しょうが、にんにく、唐辛子と混ぜてたれを作る。',null), (2,'下味をつける','鶏肉は厚みを均一に開き、酒、塩、こしょうをもみ込んで10分置き、片栗粉をまぶす。',null), (3,'揚げる','170度ほどの油で皮目から揚げ、火が通ったら少し温度を上げて表面をカリッとさせる。油を切って食べやすく切る。','最後に高温で揚げると皮が香ばしくなります。'), (4,'盛りつける','レタスを敷いた器に鶏肉をのせ、香味だれをたっぷりかける。',null)) as v(step_number, title, description, tips);

-- 52. 棒棒鶏
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '棒棒鶏', 'しっとりゆでた鶏むね肉に濃厚なごまだれをかけた冷たい一皿。', 25, 2, 'chinese', 'master', 'ばんばんじー', 'main', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '棒棒鶏')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('鶏むね肉','g',300::numeric,null), ('きゅうり','本',1::numeric,null), ('トマト','個',1::numeric,null), ('白ねりごま','大さじ',2::numeric,null), ('しょうゆ','大さじ',1.5::numeric,null), ('酢','大さじ',1::numeric,null), ('砂糖','大さじ',1::numeric,null), ('ラー油','小さじ',1::numeric,null), ('ごま油','小さじ',1::numeric,null), ('酒','大さじ',1::numeric,null), ('しょうが','片',1::numeric,'薄切り'), ('塩',null,null::numeric,'適量'), ('白ごま','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'鶏肉をゆでる','鍋に水、酒、しょうが、塩を入れて沸かし、鶏肉を入れて弱火で8分ほどゆで、火を止めてそのまま冷ます。','余熱で火を通すとしっとり仕上がります。'), (2,'野菜を切る','きゅうりは細切り、トマトは薄切りにして器に盛る。',null), (3,'たれを作る','白ねりごまにしょうゆ、酢、砂糖、ごま油を混ぜ、ゆで汁少々でのばしてラー油を加える。',null), (4,'盛りつける','鶏肉を細く裂いて野菜の上にのせ、たれをかけて白ごまを散らす。',null)) as v(step_number, title, description, tips);

-- 53. 天津飯
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '天津飯', 'ふんわり卵のカニ玉をごはんにのせ、甘酸っぱいあんをかけた丼。', 20, 2, 'chinese', 'master', 'てんしんはん', 'don', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '天津飯')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('米','g',240::numeric,'炊いたごはんとして使う'), ('卵','個',4::numeric,null), ('カニカマ','g',60::numeric,null), ('青ねぎ','本',2::numeric,null), ('ケチャップ','大さじ',2::numeric,null), ('酢','大さじ',1::numeric,null), ('砂糖','大さじ',1.5::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('鶏がらスープの素','小さじ',1::numeric,null), ('片栗粉','大さじ',1::numeric,'同量の水で溶く'), ('塩',null,null::numeric,'適量'), ('こしょう',null,null::numeric,'適量'), ('サラダ油','大さじ',1::numeric,null), ('ごま油','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'あんを作る','鍋に水、ケチャップ、酢、砂糖、しょうゆ、鶏がらスープの素を入れて煮立たせ、水溶き片栗粉でとろみをつける。',null), (2,'卵液を作る','卵を溶き、ほぐしたカニカマ、小口切りの青ねぎ、塩、こしょうを混ぜる。米は炊いておく。',null), (3,'卵を焼く','フライパンにサラダ油を熱し、卵液を流し入れて大きく混ぜ、半熟のうちに丸くまとめる。','火を通しすぎず、とろっとした状態で仕上げます。'), (4,'盛りつける','器にごはんを盛って卵をのせ、温かいあんをかけてごま油をたらす。',null)) as v(step_number, title, description, tips);

-- 54. レバニラ炒め
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'レバニラ炒め', '豚レバーとニラ、もやしを香ばしく炒めたスタミナ満点の一皿。', 20, 2, 'chinese', 'master', 'ればにらいため', 'main', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'レバニラ炒め')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('豚レバー','g',200::numeric,null), ('ニラ','束',1::numeric,null), ('もやし','g',150::numeric,null), ('にんにく','片',1::numeric,null), ('しょうが','片',1::numeric,null), ('しょうゆ','大さじ',1.5::numeric,null), ('酒','大さじ',1::numeric,null), ('オイスターソース','大さじ',1::numeric,null), ('砂糖','小さじ',1::numeric,null), ('片栗粉','大さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('こしょう',null,null::numeric,'適量'), ('サラダ油','大さじ',1.5::numeric,null), ('ごま油','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','レバーは薄く切り、水にさらして血抜きし、水気を拭いて酒半量、しょうゆ半量、片栗粉をもみ込む。ニラは5cm長さに切る。','下処理をすると臭みがやわらぎます。'), (2,'レバーを炒める','フライパンにサラダ油を熱し、にんにくとしょうがのみじん切り、レバーを炒めて色が変わったら取り出す。',null), (3,'野菜を炒める','もやしとニラを強火でさっと炒め、塩とこしょうで下味をつける。',null), (4,'合わせる','レバーを戻し、残りのしょうゆ、オイスターソース、砂糖、酒を加えて炒め合わせ、ごま油で仕上げる。',null)) as v(step_number, title, description, tips);

-- 55. 担々麺
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '担々麺', 'ごまのコクとラー油の辛みが効いた、肉みそのせの汁麺。', 25, 2, 'chinese', 'master', 'たんたんめん', 'noodle', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = '担々麺')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('中華麺','g',200::numeric,'2玉分'), ('豚ひき肉','g',150::numeric,null), ('チンゲン菜','株',1::numeric,null), ('青ねぎ','本',2::numeric,null), ('白ねりごま','大さじ',3::numeric,null), ('豆板醤','小さじ',1::numeric,null), ('甜麺醤','大さじ',1::numeric,null), ('しょうゆ','大さじ',1.5::numeric,null), ('酢','小さじ',1::numeric,null), ('ラー油','小さじ',2::numeric,null), ('にんにく','片',1::numeric,null), ('しょうが','片',1::numeric,null), ('鶏がらスープの素','小さじ',2::numeric,null), ('豆乳','ml',200::numeric,null), ('花椒',null,null::numeric,'適量'), ('サラダ油','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'肉みそを作る','フライパンにサラダ油、にんにくとしょうがのみじん切り、豆板醤を熱し、豚ひき肉を炒める。甜麺醤としょうゆ半量を加えて味をつける。',null), (2,'スープを作る','鍋に水、鶏がらスープの素、白ねりごま、残りのしょうゆ、酢を入れて温め、豆乳を加えて沸騰直前で火を止める。','豆乳は沸騰させすぎると分離しやすいです。'), (3,'麺をゆでる','中華麺を表示どおりにゆで、チンゲン菜もさっとゆでて水気を切る。',null), (4,'盛りつける','器にスープと麺を入れ、肉みそ、チンゲン菜、小口切りの青ねぎをのせ、ラー油と花椒をかける。',null)) as v(step_number, title, description, tips);

-- 56. 親子丼
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '親子丼', '鶏肉と玉ねぎを甘辛いだしで煮て、とろとろ卵でとじた定番の丼。', 20, 2, 'japanese', 'master', 'おやこどん', 'don', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '親子丼')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('米','g',240::numeric,'炊いたごはんとして使う'), ('鶏もも肉','g',250::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('卵','個',3::numeric,null), ('みつば',null,null::numeric,'適量'), ('だしの素','小さじ',0.5::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('みりん','大さじ',2::numeric,null), ('砂糖','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','米を炊く。鶏肉は一口大、玉ねぎは薄切りにし、卵はざっと溶いておく。',null), (2,'煮る','鍋に水、だしの素、しょうゆ、みりん、砂糖、玉ねぎを入れて煮立たせ、鶏肉を加えて火が通るまで煮る。',null), (3,'卵でとじる','溶き卵の3分の2を回し入れ、ふたをして半熟になったら残りを加え、みつばをのせて火を止める。','卵を2回に分けるととろとろに仕上がります。'), (4,'盛りつける','器にごはんを盛り、具と煮汁をのせる。',null)) as v(step_number, title, description, tips);

-- 57. 牛丼
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '牛丼', '牛肉と玉ねぎを甘辛く煮てごはんにのせた、家庭でも作りやすい丼。', 20, 2, 'japanese', 'master', 'ぎゅうどん', 'don', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '牛丼')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('米','g',240::numeric,'炊いたごはんとして使う'), ('牛こま切れ肉','g',250::numeric,null), ('玉ねぎ','個',1::numeric,null), ('しょうが','片',1::numeric,'千切り'), ('だしの素','小さじ',0.5::numeric,null), ('しょうゆ','大さじ',3::numeric,null), ('みりん','大さじ',2::numeric,null), ('酒','大さじ',2::numeric,null), ('砂糖','大さじ',1.5::numeric,null), ('紅生姜',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','米を炊く。玉ねぎは薄切り、牛肉は食べやすい大きさに切る。',null), (2,'煮る','鍋に水、だしの素、しょうゆ、みりん、酒、砂糖、しょうが、玉ねぎを入れて煮立たせ、玉ねぎがしんなりするまで煮る。',null), (3,'牛肉を加える','牛肉をほぐしながら加え、アクを取りつつ5分ほど煮て味を含ませる。','牛肉は煮すぎると固くなるので短時間で仕上げます。'), (4,'盛りつける','器にごはんを盛り、具と煮汁をのせて紅生姜を添える。',null)) as v(step_number, title, description, tips);

-- 58. 豚丼
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '豚丼', '豚肉を甘辛いタレで香ばしく焼いてごはんにのせた丼。', 20, 2, 'japanese', 'master', 'ぶたどん', 'don', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '豚丼')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('米','g',240::numeric,'炊いたごはんとして使う'), ('豚ロース','g',250::numeric,'薄切り'), ('玉ねぎ','個',0.5::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('みりん','大さじ',2::numeric,null), ('酒','大さじ',1::numeric,null), ('砂糖','大さじ',1::numeric,null), ('にんにく','片',0.5::numeric,'すりおろす'), ('サラダ油','小さじ',1::numeric,null), ('青ねぎ','本',1::numeric,null), ('白ごま',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','米を炊く。豚肉は食べやすく切り、玉ねぎは薄切りにする。調味料とにんにくを混ぜてタレを作る。',null), (2,'焼く','フライパンにサラダ油を熱し、玉ねぎを炒めてから豚肉を加え、色が変わるまで焼く。',null), (3,'タレを絡める','タレを加えて煮詰めながら肉に絡め、照りが出たら火を止める。','タレを少し煮詰めると香ばしくなります。'), (4,'盛りつける','器にごはんを盛って肉をのせ、小口切りの青ねぎと白ごまを散らす。',null)) as v(step_number, title, description, tips);

-- 59. 天丼
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '天丼', 'えびと野菜の天ぷらに甘辛いタレをかけた、ごちそう感のある丼。', 35, 2, 'japanese', 'master', 'てんどん', 'don', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = '天丼')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('米','g',240::numeric,'炊いたごはんとして使う'), ('えび','尾',6::numeric,null), ('かぼちゃ','g',80::numeric,null), ('なす','本',1::numeric,null), ('ししとう','本',4::numeric,null), ('天ぷら粉','g',100::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('みりん','大さじ',2::numeric,null), ('砂糖','大さじ',1::numeric,null), ('だしの素','小さじ',0.5::numeric,null), ('サラダ油',null,null::numeric,'揚げ油適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'タレを作る','小鍋にしょうゆ、みりん、砂糖、だしの素、水50mlを入れてひと煮立ちさせ、タレを作る。米は炊いておく。',null), (2,'下ごしらえ','えびは殻と背わたを取り、腹側に切り込みを入れてまっすぐにする。かぼちゃは薄切り、なすは縦に切り込みを入れて扇形に開く。',null), (3,'揚げる','天ぷら粉を冷水でさっと溶いて衣を作り、具材にまぶして170〜180度の油で揚げる。','衣は混ぜすぎないことがサクッと揚げるコツです。'), (4,'盛りつける','器にごはんを盛り、天ぷらをのせて温かいタレをかける。',null)) as v(step_number, title, description, tips);

-- 60. 中華丼
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '中華丼', '肉と魚介、野菜のあんかけをごはんにたっぷりかけた丼。', 25, 2, 'chinese', 'master', 'ちゅうかどん', 'don', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '中華丼')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('米','g',240::numeric,'炊いたごはんとして使う'), ('豚こま切れ肉','g',120::numeric,null), ('えび','g',80::numeric,null), ('いか','g',60::numeric,null), ('白菜','g',200::numeric,null), ('にんじん','本',0.5::numeric,null), ('しいたけ','個',2::numeric,null), ('きくらげ','g',4::numeric,'乾燥'), ('うずら卵','個',4::numeric,'ゆでたもの'), ('しょうが','片',1::numeric,null), ('鶏がらスープの素','小さじ',1::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('酒','大さじ',1::numeric,null), ('オイスターソース','小さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('こしょう',null,null::numeric,'適量'), ('片栗粉','大さじ',1.5::numeric,'同量の水で溶く'), ('サラダ油','大さじ',1::numeric,null), ('ごま油','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','米を炊く。きくらげは戻して一口大にちぎり、野菜は食べやすく切る。えびは背わたを取り、いかは切り込みを入れて切る。',null), (2,'炒める','フライパンにサラダ油としょうがのみじん切りを熱し、豚肉、えび、いかを炒める。',null), (3,'煮る','にんじん、白菜、しいたけ、きくらげを加えて炒め、水と調味料、うずら卵を加えて煮る。',null), (4,'仕上げる','水溶き片栗粉でとろみをつけ、ごま油を加える。器にごはんを盛り、あんをかける。',null)) as v(step_number, title, description, tips);

-- 61. 3色そぼろ丼
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '3色そぼろ丼', '鶏そぼろ、炒り卵、ほうれん草の3色がきれいな甘辛い丼。', 20, 2, 'japanese', 'master', 'さんしょくそぼろどん', 'don', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '3色そぼろ丼')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('米','g',240::numeric,'炊いたごはんとして使う'), ('鶏ひき肉','g',200::numeric,null), ('卵','個',2::numeric,null), ('ほうれん草','g',100::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('砂糖','大さじ',2::numeric,null), ('酒','大さじ',1::numeric,null), ('みりん','大さじ',1::numeric,null), ('しょうが','片',1::numeric,'すりおろす'), ('塩',null,null::numeric,'適量'), ('サラダ油','小さじ',1::numeric,null), ('白ごま',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'そぼろを作る','米を炊く。鍋に鶏ひき肉、しょうゆ、砂糖半量、酒、みりん、しょうがを入れて火にかけ、菜箸でほぐしながら汁気がなくなるまで炒り煮する。',null), (2,'炒り卵を作る','卵に残りの砂糖と塩少々を混ぜ、サラダ油を熱したフライパンで細かく炒る。','弱火で混ぜ続けると細かい炒り卵になります。'), (3,'ほうれん草をゆでる','ほうれん草をゆでて水に取り、水気を絞って細かく刻み、塩少々で味をつける。',null), (4,'盛りつける','器にごはんを盛り、そぼろ、炒り卵、ほうれん草を彩りよくのせて白ごまを散らす。',null)) as v(step_number, title, description, tips);

-- 62. ビビンバ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ビビンバ', '甘辛い牛肉とナムル、卵をごはんにのせて混ぜて食べる韓国風の丼。', 30, 2, 'other', 'master', 'びびんば', 'don', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = 'ビビンバ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('米','g',240::numeric,'炊いたごはんとして使う'), ('牛肉','g',180::numeric,null), ('ほうれん草','g',100::numeric,null), ('にんじん','本',0.5::numeric,null), ('もやし','g',120::numeric,null), ('卵','個',2::numeric,null), ('コチュジャン','大さじ',1.5::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('砂糖','大さじ',1::numeric,null), ('酒','大さじ',1::numeric,null), ('にんにく','片',1::numeric,'すりおろす'), ('ごま油','大さじ',2::numeric,null), ('塩',null,null::numeric,'適量'), ('白ごま','小さじ',1::numeric,null), ('サラダ油','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'ナムルを作る','米を炊く。ほうれん草ともやしはそれぞれゆでて水気を絞り、ごま油半量、塩、にんにく半量で和える。にんじんは細切りにしてさっと炒め、同様に味をつける。',null), (2,'牛肉を炒める','牛肉にしょうゆ半量、砂糖、酒、にんにく残りをもみ込み、フライパンで炒める。',null), (3,'目玉焼きを作る','サラダ油で目玉焼きを2つ焼く。コチュジャンに残りのしょうゆとごま油少々を混ぜてタレを作る。',null), (4,'盛りつける','器にごはんを盛り、ナムル、牛肉、目玉焼きをのせ、タレと白ごまをかける。よく混ぜて食べる。',null)) as v(step_number, title, description, tips);

-- 63. カレーライス
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'カレーライス', '牛肉と野菜を煮込んだ、家庭の定番のまろやかなカレー。', 45, 2, 'japanese', 'master', 'かれーらいす', 'don', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'カレーライス')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('米','g',240::numeric,'炊いたごはんとして使う'), ('牛肉','g',200::numeric,null), ('玉ねぎ','個',1::numeric,null), ('じゃがいも','個',2::numeric,null), ('にんじん','本',1::numeric,null), ('カレールー','g',40::numeric,null), ('サラダ油','大さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('こしょう',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','米を炊く。牛肉は一口大、玉ねぎはくし形、じゃがいもとにんじんは乱切りにする。',null), (2,'炒める','鍋にサラダ油を熱し、牛肉を炒めて色が変わったら玉ねぎ、にんじん、じゃがいもを加えて炒める。',null), (3,'煮込む','水を加えて沸騰させ、アクを取りながら野菜が柔らかくなるまで20分ほど煮る。',null), (4,'ルーを溶かす','火を止めてカレールーを溶かし入れ、弱火でとろみがつくまで煮る。器にごはんとカレーを盛る。','ルーは火を止めてから溶かすとダマになりにくいです。')) as v(step_number, title, description, tips);

-- 64. ドライカレー
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ドライカレー', 'ひき肉と野菜をカレー粉で炒めた、汁気のないスパイシーな一皿。', 25, 2, 'japanese', 'master', 'どらいかれー', 'don', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'ドライカレー')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('米','g',240::numeric,'炊いたごはんとして使う'), ('合いびき肉','g',250::numeric,null), ('玉ねぎ','個',1::numeric,null), ('にんじん','本',0.5::numeric,null), ('ピーマン','個',2::numeric,null), ('にんにく','片',1::numeric,null), ('しょうが','片',1::numeric,null), ('カレー粉','大さじ',1.5::numeric,null), ('ケチャップ','大さじ',2::numeric,null), ('ウスターソース','大さじ',1::numeric,null), ('しょうゆ','小さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('こしょう',null,null::numeric,'適量'), ('サラダ油','大さじ',1::numeric,null), ('卵','個',2::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','米を炊く。玉ねぎ、にんじん、ピーマン、にんにく、しょうがはみじん切りにする。',null), (2,'炒める','フライパンにサラダ油を熱し、にんにくとしょうが、玉ねぎを炒め、ひき肉を加えてほぐしながら炒める。',null), (3,'味をつける','にんじんとピーマンを加えて炒め、カレー粉を振り入れて香りを出し、ケチャップ、ウスターソース、しょうゆ、塩、こしょうで味を調える。','カレー粉は油で炒めると香りが引き立ちます。'), (4,'盛りつける','目玉焼きを焼き、器にごはんとドライカレーを盛ってのせる。',null)) as v(step_number, title, description, tips);

-- 65. 鶏ごぼう炊き込みごはん
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鶏ごぼう炊き込みごはん', '鶏肉とごぼうのうまみがごはんにしみた、ほっとする味わいの炊き込みごはん。', 60, 2, 'japanese', 'master', 'とりごぼうたきこみごはん', 'don', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '鶏ごぼう炊き込みごはん')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('米','g',300::numeric,null), ('鶏もも肉','g',180::numeric,null), ('ごぼう','本',0.5::numeric,null), ('にんじん','本',0.5::numeric,null), ('しいたけ','個',3::numeric,null), ('油揚げ','枚',1::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('みりん','大さじ',2::numeric,null), ('酒','大さじ',1::numeric,null), ('だしの素','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'米を浸す','米を洗って30分ほど水に浸し、ざるに上げて水気を切る。',null), (2,'具を切る','鶏肉は小さめの一口大、ごぼうはささがきにして水にさらし、にんじんは細切り、しいたけと油揚げは薄切りにする。',null), (3,'炊く','炊飯器に米、調味料、だしの素を入れ、水を2合の目盛りまで加えて混ぜ、具材をのせて炊く。','具材は混ぜ込まず上にのせると炊きムラが少なくなります。'), (4,'蒸らす','炊き上がったら10分蒸らし、全体をさっくり混ぜて器に盛る。',null)) as v(step_number, title, description, tips);

-- 66. ソース焼きそば
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ソース焼きそば', '豚肉と野菜をソースで炒めた、屋台風の香ばしい焼きそば。', 15, 2, 'japanese', 'master', 'そーすやきそば', 'noodle', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'ソース焼きそば')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('焼きそば麺','g',300::numeric,'2玉分'), ('豚バラ肉','g',150::numeric,null), ('キャベツ','g',200::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('にんじん','本',0.5::numeric,null), ('ピーマン','個',1::numeric,null), ('もやし','g',100::numeric,null), ('中濃ソース','大さじ',4::numeric,null), ('しょうゆ','小さじ',1::numeric,null), ('酒','大さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('こしょう',null,null::numeric,'適量'), ('サラダ油','大さじ',1::numeric,null), ('青のり',null,null::numeric,'適量'), ('紅生姜',null,null::numeric,'適量'), ('かつお節',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','豚肉は食べやすく切り、キャベツはざく切り、玉ねぎとピーマンは薄切り、にんじんは細切りにする。麺は袋の上からほぐしておく。',null), (2,'具を炒める','フライパンにサラダ油を熱し、豚肉を炒めて色が変わったら野菜を加え、塩とこしょうで下味をつけて炒める。',null), (3,'麺を加える','麺と酒を加えてほぐしながら炒め、中濃ソースとしょうゆを回し入れて全体に絡める。','麺を少し焼きつけると香ばしくなります。'), (4,'盛りつける','器に盛り、青のり、かつお節、紅生姜をのせる。',null)) as v(step_number, title, description, tips);

-- 67. 焼きうどん
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '焼きうどん', 'だしのうまみを効かせた、具だくさんの醤油味焼きうどん。', 20, 2, 'japanese', 'master', 'やきうどん', 'noodle', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '焼きうどん')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('うどん','g',400::numeric,null), ('豚バラ肉','g',150::numeric,null), ('キャベツ','g',150::numeric,null), ('にんじん','個',0.5::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('もやし','g',100::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('みりん','大さじ',1::numeric,null), ('だしの素','小さじ',1::numeric,null), ('サラダ油','大さじ',1::numeric,null), ('かつお節',null,null::numeric,'適量'), ('青のり',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'具材を切る','豚バラ肉は食べやすい大きさに切り、キャベツはざく切り、にんじんと玉ねぎは薄切りにする。うどんは袋の表示どおりに温めてほぐしておく。',null), (2,'肉と野菜を炒める','フライパンにサラダ油を熱し、豚バラ肉を炒めて色が変わったら、にんじん、玉ねぎ、キャベツ、もやしの順に加えて炒める。','野菜は炒めすぎず、シャキッと感を残す。'), (3,'うどんを合わせる','うどんを加えてほぐしながら炒め、しょうゆ、みりん、だしの素を回し入れて全体に味をなじませる。',null), (4,'仕上げる','器に盛り、かつお節と青のりをのせる。',null)) as v(step_number, title, description, tips);

-- 68. ざるそば
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ざるそば', '冷たく締めたそばを、薬味とつゆでさっぱり味わう定番。', 15, 2, 'japanese', 'master', 'ざるそば', 'noodle', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'ざるそば')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('そば','g',200::numeric,null), ('めんつゆ','ml',100::numeric,'水で希釈する'), ('長ねぎ','本',0.5::numeric,null), ('わさび',null,null::numeric,'適量'), ('海苔',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'薬味を用意する','長ねぎは小口切りにし、めんつゆは表示どおりに水で希釈して冷やしておく。',null), (2,'そばをゆでる','たっぷりの湯でそばを表示時間どおりにゆでる。','ゆですぎると香りと歯ごたえが落ちるので時間厳守。'), (3,'冷水で締める','ざるにあけて流水でもみ洗いし、氷水でしっかり締めて水気をよく切る。',null), (4,'盛り付ける','器にそばを盛って刻んだ海苔をのせ、つゆに長ねぎとわさびを添える。',null)) as v(step_number, title, description, tips);

-- 69. ミートソーススパゲティ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ミートソーススパゲティ', 'ひき肉と野菜を煮込んだ、コクのある自家製ミートソース。', 40, 2, 'western', 'master', 'みーとそーすすぱげてぃ', 'noodle', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = 'ミートソーススパゲティ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('パスタ','g',200::numeric,null), ('合いびき肉','g',200::numeric,null), ('玉ねぎ','個',1::numeric,null), ('にんじん','個',0.5::numeric,null), ('セロリ','本',0.5::numeric,null), ('にんにく','個',1::numeric,null), ('トマト缶','缶',1::numeric,null), ('ケチャップ','大さじ',2::numeric,null), ('コンソメ','小さじ',1::numeric,null), ('オリーブオイル','大さじ',1::numeric,null), ('塩','小さじ',0.5::numeric,null), ('こしょう',null,null::numeric,'適量'), ('粉チーズ',null,null::numeric,'適量'), ('パセリ',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'野菜を刻む','玉ねぎ、にんじん、セロリ、にんにくはみじん切りにする。',null), (2,'ソースを煮込む','鍋にオリーブオイルとにんにくを入れて香りを出し、野菜をしんなりするまで炒める。合いびき肉を加えてほぐしながら炒め、トマト缶、ケチャップ、コンソメを入れて弱火で20分ほど煮込む。','時々混ぜて焦げ付きを防ぐ。'), (3,'味を調える','塩とこしょうで味を調える。',null), (4,'パスタと合わせる','塩を加えた湯でパスタを表示時間どおりにゆで、湯を切って器に盛り、ソースをかけて粉チーズとパセリを散らす。',null)) as v(step_number, title, description, tips);

-- 70. 醤油ラーメン
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '醤油ラーメン', '鶏ガラベースの澄んだスープで食べる、昔ながらの一杯。', 20, 2, 'chinese', 'master', 'しょうゆらーめん', 'noodle', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '醤油ラーメン')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('中華麺','g',240::numeric,null), ('焼き豚','枚',4::numeric,null), ('メンマ','g',60::numeric,null), ('長ねぎ','本',0.5::numeric,null), ('卵','個',2::numeric,null), ('海苔','枚',2::numeric,null), ('鶏がらスープの素','大さじ',1::numeric,null), ('しょうゆ','大さじ',3::numeric,null), ('みりん','大さじ',1::numeric,null), ('ごま油','小さじ',1::numeric,null), ('にんにく','個',0.5::numeric,null), ('しょうが','g',5::numeric,null), ('塩',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'卵をゆでる','卵は沸騰した湯で7分ゆでて冷水に取り、殻をむいて半分に切る。長ねぎは小口切りにする。',null), (2,'スープを作る','鍋に水700ml、鶏がらスープの素、しょうゆ、みりん、すりおろしたにんにくとしょうがを入れて温め、塩で味を調えてごま油を加える。',null), (3,'麺をゆでる','別の鍋で中華麺を表示時間どおりにゆで、湯をしっかり切る。','麺の湯切りが甘いとスープが薄まる。'), (4,'盛り付ける','温めた器にスープと麺を入れ、焼き豚、メンマ、卵、海苔、長ねぎをのせる。',null)) as v(step_number, title, description, tips);

-- 71. みそラーメン
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'みそラーメン', '香ばしいみそスープに野菜とバターが合う、濃厚な一杯。', 20, 2, 'chinese', 'master', 'みそらーめん', 'noodle', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'みそラーメン')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('中華麺','g',240::numeric,null), ('豚ひき肉','g',100::numeric,null), ('もやし','g',150::numeric,null), ('コーン缶','g',60::numeric,null), ('バター','g',10::numeric,null), ('長ねぎ','本',0.5::numeric,null), ('味噌','大さじ',3::numeric,null), ('鶏がらスープの素','大さじ',1::numeric,null), ('しょうゆ','小さじ',1::numeric,null), ('にんにく','個',1::numeric,null), ('しょうが','g',5::numeric,null), ('ごま油','大さじ',1::numeric,null), ('すりごま','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'具材を炒める','鍋にごま油を熱し、みじん切りのにんにくとしょうがを炒めて香りを出し、豚ひき肉ともやしを加えて炒める。',null), (2,'スープを作る','水700mlと鶏がらスープの素を加えて煮立て、味噌を溶き入れ、しょうゆとすりごまで味を調える。','味噌は煮立てすぎると風味が飛ぶので、入れた後は沸騰させない。'), (3,'麺をゆでる','別の鍋で中華麺を表示時間どおりにゆで、湯をしっかり切る。',null), (4,'盛り付ける','器に麺とスープを入れ、コーン、小口切りの長ねぎ、バターをのせる。',null)) as v(step_number, title, description, tips);

-- 72. 冷やし中華
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '冷やし中華', '酸味の効いたたれと彩り具材で食べる、夏の定番麺。', 25, 2, 'chinese', 'master', 'ひやしちゅうか', 'noodle', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '冷やし中華')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('中華麺','g',240::numeric,null), ('ハム','枚',4::numeric,null), ('きゅうり','本',1::numeric,null), ('卵','個',2::numeric,null), ('トマト','個',1::numeric,null), ('しょうゆ','大さじ',3::numeric,null), ('酢','大さじ',3::numeric,null), ('砂糖','大さじ',2::numeric,null), ('ごま油','大さじ',1::numeric,null), ('サラダ油','小さじ',1::numeric,null), ('からし',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'たれを作る','しょうゆ、酢、砂糖、ごま油を混ぜて砂糖を溶かし、冷蔵庫で冷やしておく。',null), (2,'具材を切る','ハムときゅうりは細切りにし、トマトはくし形に切る。卵は溶いてサラダ油をひいたフライパンで薄焼きにし、細切りにする。',null), (3,'麺をゆでる','中華麺を表示時間どおりにゆで、冷水でしっかり締めて水気をよく切る。','水気が残るとたれが薄まるので、ざるでよく振って切る。'), (4,'盛り付ける','器に麺を盛り、具材を彩りよく並べてたれをかけ、からしを添える。',null)) as v(step_number, title, description, tips);

-- 73. コールスローサラダ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'コールスローサラダ', '刻み野菜を甘酸っぱいマヨネーズで和えた、洋食の付け合わせ。', 15, 2, 'western', 'master', 'こーるすろーさらだ', 'salad', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'コールスローサラダ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('キャベツ','g',300::numeric,null), ('にんじん','個',0.5::numeric,null), ('コーン缶','g',50::numeric,null), ('マヨネーズ','大さじ',4::numeric,null), ('酢','大さじ',1::numeric,null), ('砂糖','小さじ',2::numeric,null), ('塩','小さじ',0.5::numeric,null), ('こしょう',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'野菜を刻む','キャベツとにんじんは粗みじん切りにする。',null), (2,'塩もみする','塩を振って混ぜ、10分ほど置いてから水気をしっかり絞る。','水気を絞ると水っぽくならず味がぼやけない。'), (3,'和える','ボウルに野菜とコーンを入れ、マヨネーズ、酢、砂糖、こしょうを加えてよく混ぜる。',null), (4,'冷やす','冷蔵庫で30分ほど冷やして味をなじませる。',null)) as v(step_number, title, description, tips);

-- 74. もやしナムル
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'もやしナムル', 'ごま油の香りが食欲をそそる、箸休めにぴったりの一品。', 10, 2, 'other', 'master', 'もやしなむる', 'side', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'もやしナムル')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('もやし','g',200::numeric,null), ('きゅうり','本',0.5::numeric,null), ('にんじん','g',50::numeric,null), ('ごま油','大さじ',1::numeric,null), ('しょうゆ','小さじ',2::numeric,null), ('鶏がらスープの素','小さじ',0.5::numeric,null), ('すりごま','大さじ',1::numeric,null), ('にんにく','個',0.5::numeric,null), ('塩',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'野菜を切る','きゅうりとにんじんは細切りにする。にんにくはすりおろす。',null), (2,'もやしをゆでる','もやしとにんじんをさっとゆで、ざるにあけて粗熱を取り、水気を絞る。','ゆですぎると歯ごたえがなくなるので1分程度でよい。'), (3,'和える','ボウルにもやし、にんじん、きゅうりを入れ、ごま油、しょうゆ、鶏がらスープの素、にんにく、すりごまを加えて混ぜ、塩で味を調える。',null)) as v(step_number, title, description, tips);

-- 75. きゅうりの浅漬け
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'きゅうりの浅漬け', '塩と酢でさっぱり漬けた、食卓の箸休め。', 10, 2, 'japanese', 'master', 'きゅうりのあさづけ', 'side', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'きゅうりの浅漬け')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('きゅうり','本',2::numeric,null), ('塩','小さじ',1::numeric,null), ('砂糖','小さじ',1::numeric,null), ('酢','小さじ',2::numeric,null), ('しょうが','g',5::numeric,null), ('白ごま','小さじ',1::numeric,null), ('唐辛子',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'きゅうりを切る','きゅうりは両端を落として乱切りにし、しょうがは千切りにする。',null), (2,'漬ける','袋にきゅうり、塩、砂糖、酢、しょうが、輪切りの唐辛子を入れてよくもみ、空気を抜いて冷蔵庫で1時間以上置く。','途中で一度もみ直すと味が均一に入る。'), (3,'仕上げる','水気を軽く切って器に盛り、白ごまを振る。',null)) as v(step_number, title, description, tips);

-- 76. マカロニサラダ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'マカロニサラダ', 'マヨネーズで和えた、どこか懐かしい洋風サラダ。', 20, 2, 'western', 'master', 'まかろにさらだ', 'salad', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'マカロニサラダ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('マカロニ','g',100::numeric,null), ('きゅうり','本',0.5::numeric,null), ('にんじん','g',50::numeric,null), ('ハム','枚',3::numeric,null), ('卵','個',1::numeric,null), ('マヨネーズ','大さじ',4::numeric,null), ('酢','小さじ',1::numeric,null), ('砂糖','小さじ',1::numeric,null), ('粒マスタード','小さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('こしょう',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'具材を用意する','きゅうりは薄切りにして塩もみし、水気を絞る。にんじんは細切りにし、ハムは短冊切りにする。卵はゆでて粗く刻む。',null), (2,'マカロニをゆでる','マカロニを表示時間より少し長めにゆで、ざるにあけて冷ます。','少しやわらかめにゆでると味がなじみやすい。'), (3,'和える','ボウルにマカロニと具材を入れ、マヨネーズ、酢、砂糖、粒マスタードを加えて混ぜ、塩とこしょうで味を調える。',null), (4,'冷やす','冷蔵庫で30分ほど冷やしてから盛り付ける。',null)) as v(step_number, title, description, tips);

-- 77. シーザーサラダ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'シーザーサラダ', '粉チーズとクルトンが効いた、濃厚ドレッシングのサラダ。', 20, 2, 'western', 'master', 'しーざーさらだ', 'salad', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'シーザーサラダ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('ロメインレタス','g',200::numeric,null), ('ベーコン','g',40::numeric,null), ('食パン','枚',1::numeric,null), ('卵','個',1::numeric,null), ('粉チーズ','大さじ',2::numeric,null), ('マヨネーズ','大さじ',3::numeric,null), ('ヨーグルト','大さじ',2::numeric,null), ('レモン汁','小さじ',1::numeric,null), ('にんにく','個',0.5::numeric,null), ('オリーブオイル','大さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('こしょう',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'ドレッシングを作る','マヨネーズ、ヨーグルト、粉チーズの半量、レモン汁、すりおろしたにんにくを混ぜ、塩とこしょうで味を調える。',null), (2,'クルトンとベーコン','食パンは小さく切ってオリーブオイルでこんがり焼き、ベーコンは細切りにしてカリッと炒める。卵は6分ゆでて半熟にし、殻をむく。',null), (3,'盛り付ける','ちぎったロメインレタスを器に盛り、ドレッシングをかけ、クルトン、ベーコン、半分に切った卵をのせ、残りの粉チーズとこしょうを振る。','レタスは冷水にさらして水気を切るとシャキッとする。')) as v(step_number, title, description, tips);

-- 78. 中華風春雨サラダ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '中華風春雨サラダ', '酸味とごま油が効いた、つるっと食べられる春雨サラダ。', 20, 2, 'chinese', 'master', 'ちゅうかふうはるさめさらだ', 'salad', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '中華風春雨サラダ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('春雨','g',50::numeric,null), ('きゅうり','本',1::numeric,null), ('ハム','枚',3::numeric,null), ('卵','個',1::numeric,null), ('にんじん','g',50::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('酢','大さじ',2::numeric,null), ('砂糖','大さじ',1::numeric,null), ('ごま油','大さじ',1::numeric,null), ('すりごま','大さじ',1::numeric,null), ('サラダ油','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'春雨を戻す','春雨は表示どおりにゆでて冷水で締め、水気を切って食べやすい長さに切る。',null), (2,'具材を切る','きゅうり、にんじん、ハムは細切りにする。卵は溶いてサラダ油をひいたフライパンで薄焼きにし、細切りにする。',null), (3,'たれと和える','しょうゆ、酢、砂糖、ごま油を混ぜて砂糖を溶かし、春雨と具材を加えてよく和え、すりごまを振る。','少し置いてから食べると味がなじむ。')) as v(step_number, title, description, tips);

-- 79. たこわさ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'たこわさ', 'わさびの辛みが効いた、おつまみに最適な一品。', 15, 2, 'japanese', 'master', 'たこわさ', 'side', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'たこわさ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('たこ','g',150::numeric,null), ('わさび','小さじ',2::numeric,null), ('しょうゆ','小さじ',1::numeric,null), ('酒','大さじ',1::numeric,null), ('みりん','小さじ',1::numeric,null), ('塩','小さじ',0.5::numeric,null), ('青じそ','枚',2::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'たこを切る','ゆでたこは一口大に切る。',null), (2,'下味をつける','ボウルにたこ、酒、みりん、塩を入れて混ぜ、10分ほど置いて水気を切る。',null), (3,'わさびで和える','わさびとしょうゆを加えてよく混ぜ、冷蔵庫で30分ほど冷やして味をなじませる。','わさびは好みで量を加減する。'), (4,'盛り付ける','青じそを敷いた器に盛る。',null)) as v(step_number, title, description, tips);

-- 80. ベイクドチーズケーキ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ベイクドチーズケーキ', 'しっとり濃厚な、定番の焼きチーズケーキ。', 70, 2, 'western', 'master', 'べいくどちーずけーき', 'dessert', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = 'ベイクドチーズケーキ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('クリームチーズ','g',200::numeric,null), ('グラニュー糖','g',60::numeric,null), ('卵','個',2::numeric,null), ('生クリーム','ml',100::numeric,null), ('薄力粉','大さじ',2::numeric,null), ('レモン汁','大さじ',1::numeric,null), ('ビスケット','g',80::numeric,null), ('バター','g',40::numeric,null), ('バニラエッセンス',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'土台を作る','ビスケットを細かく砕いて溶かしバターと混ぜ、型の底に敷き詰めて冷蔵庫で冷やす。',null), (2,'生地を作る','室温に戻したクリームチーズをなめらかに練り、グラニュー糖、溶き卵、生クリーム、レモン汁、バニラエッセンスの順に加えて混ぜ、薄力粉をふるい入れてさっくり混ぜる。','材料は室温に戻しておくとダマになりにくい。'), (3,'焼く','型に生地を流し入れ、170度に予熱したオーブンで40分ほど焼く。',null), (4,'冷やす','粗熱が取れたら冷蔵庫で半日ほど冷やしてから切り分ける。','よく冷やすとしっとりして切りやすい。')) as v(step_number, title, description, tips);

-- 81. チョコチップクッキー
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'チョコチップクッキー', '外はさっくり、中はしっとりの手作りクッキー。', 40, 2, 'western', 'master', 'ちょこちっぷくっきー', 'dessert', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'チョコチップクッキー')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('薄力粉','g',150::numeric,null), ('バター','g',80::numeric,null), ('グラニュー糖','g',60::numeric,null), ('卵','個',1::numeric,null), ('チョコチップ','g',60::numeric,null), ('ベーキングパウダー','小さじ',1::numeric,null), ('バニラエッセンス',null,null::numeric,'適量'), ('塩',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'生地を作る','室温に戻したバターにグラニュー糖を加えて白っぽくなるまで混ぜ、溶き卵とバニラエッセンスを加える。',null), (2,'粉類を混ぜる','薄力粉、ベーキングパウダー、塩をふるい入れてさっくり混ぜ、チョコチップを加える。','練りすぎると硬くなるので、粉気が消えたら止める。'), (3,'成形して焼く','生地を一口大に丸めて天板に並べ、軽く押さえて170度に予熱したオーブンで12分ほど焼く。',null), (4,'冷ます','天板の上で粗熱を取り、網に移して冷ます。',null)) as v(step_number, title, description, tips);

-- 82. カスタードプリン
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'カスタードプリン', 'カラメルのほろ苦さが合う、なめらかな蒸しプリン。', 50, 2, 'western', 'master', 'かすたーどぷりん', 'dessert', 'normal'
  where not exists (select 1 from recipes where scope='master' and name = 'カスタードプリン')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('牛乳','ml',300::numeric,null), ('卵','個',3::numeric,null), ('グラニュー糖','g',80::numeric,'カラメル用を含む'), ('バニラエッセンス',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'カラメルを作る','グラニュー糖のうち30gと水大さじ1を小鍋に入れて火にかけ、茶色くなったら火を止めて器に流し入れる。','焦げやすいので色がついたらすぐ火を止める。'), (2,'プリン液を作る','卵に残りのグラニュー糖を加えて混ぜ、温めた牛乳を少しずつ加え、バニラエッセンスを入れてこす。','泡立てないように静かに混ぜるとなめらかになる。'), (3,'蒸す','器にプリン液を注ぎ、湯を張った鍋で弱火で15分ほど蒸し、火を止めてそのまま10分置く。',null), (4,'冷やす','粗熱が取れたら冷蔵庫で冷やしてから食べる。',null)) as v(step_number, title, description, tips);

-- 83. チョコレートブラウニー
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'チョコレートブラウニー', '濃厚なチョコレートとくるみの食感が楽しめる焼き菓子。', 45, 2, 'western', 'master', 'ちょこれーとぶらうにー', 'dessert', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'チョコレートブラウニー')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('チョコレート','g',100::numeric,null), ('バター','g',70::numeric,null), ('グラニュー糖','g',70::numeric,null), ('卵','個',2::numeric,null), ('薄力粉','g',50::numeric,null), ('ココアパウダー','大さじ',1::numeric,null), ('くるみ','g',30::numeric,null), ('塩',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'チョコを溶かす','チョコレートとバターを湯せんで溶かして混ぜる。',null), (2,'生地を作る','グラニュー糖と溶き卵を加えて混ぜ、薄力粉、ココアパウダー、塩をふるい入れてさっくり混ぜ、粗く刻んだくるみを加える。',null), (3,'焼く','型に生地を流し入れ、170度に予熱したオーブンで20分ほど焼く。','焼きすぎるとパサつくので、中心が少ししっとりする程度で止める。'), (4,'切り分ける','冷めてから型から外し、食べやすい大きさに切る。',null)) as v(step_number, title, description, tips);

-- 84. ホットケーキ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ホットケーキ', 'ふんわり焼き上げた、朝食やおやつにぴったりの一枚。', 20, 2, 'western', 'master', 'ほっとけーき', 'dessert', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'ホットケーキ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('ホットケーキミックス','g',200::numeric,null), ('牛乳','ml',150::numeric,null), ('卵','個',1::numeric,null), ('バター','g',20::numeric,null), ('サラダ油','小さじ',1::numeric,null), ('メープルシロップ',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'生地を作る','ボウルに卵と牛乳を混ぜ、ホットケーキミックスを加えてさっくり混ぜる。','混ぜすぎると膨らみにくくなるので、粉気が少し残る程度でよい。'), (2,'焼く','サラダ油を薄くひいたフライパンを弱火で熱し、生地を流し入れて表面に泡が出てきたら裏返し、さらに2分ほど焼く。',null), (3,'仕上げる','器に重ねてバターをのせ、メープルシロップをかける。',null)) as v(step_number, title, description, tips);

-- 85. コーヒーゼリー
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'コーヒーゼリー', 'ほろ苦いゼリーにクリームをかけた、大人のデザート。', 15, 2, 'western', 'master', 'こーひーぜりー', 'dessert', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'コーヒーゼリー')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('コーヒー','ml',400::numeric,null), ('ゼラチン','g',5::numeric,null), ('グラニュー糖','大さじ',3::numeric,null), ('生クリーム','ml',50::numeric,null), ('ミント',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'ゼラチンを戻す','ゼラチンは水大さじ2に振り入れてふやかしておく。',null), (2,'コーヒーに溶かす','温かいコーヒーにグラニュー糖を溶かし、ふやかしたゼラチンを加えてよく混ぜる。','沸騰させると固まりにくくなるので、温める程度にする。'), (3,'冷やし固める','器に注いで粗熱を取り、冷蔵庫で2時間以上冷やし固める。',null), (4,'仕上げる','食べる直前に生クリームをかけ、ミントを添える。',null)) as v(step_number, title, description, tips);

-- 86. ひじき煮
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ひじき煮', 'ひじきと野菜を甘辛く煮た、作り置きにも便利な常備菜。', 30, 2, 'japanese', 'master', 'ひじきに', 'side', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = 'ひじき煮')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('ひじき','g',20::numeric,'乾燥'), ('にんじん','個',0.5::numeric,null), ('油揚げ','枚',1::numeric,null), ('干ししいたけ','個',2::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('みりん','大さじ',2::numeric,null), ('砂糖','大さじ',1::numeric,null), ('酒','大さじ',1::numeric,null), ('だしの素','小さじ',1::numeric,null), ('サラダ油','小さじ',2::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','ひじきは水で戻して洗い、水気を切る。干ししいたけは水で戻して薄切りにし、にんじんは細切り、油揚げは油抜きして細切りにする。',null), (2,'炒める','鍋にサラダ油を熱し、ひじき、にんじん、しいたけ、油揚げを炒める。',null), (3,'煮る','水200ml、だしの素、酒、みりん、砂糖、しょうゆを加え、落としぶたをして弱火で15分ほど煮る。','煮汁がほぼなくなるまで煮ると味がしっかり入る。'), (4,'仕上げる','火を止めてそのまま冷まし、味をなじませてから盛り付ける。',null)) as v(step_number, title, description, tips);

-- 87. 鮭のホイル焼き
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鮭のホイル焼き', '野菜と一緒に蒸し焼きにした、ふっくら柔らかい鮭。', 25, 2, 'japanese', 'master', 'さけのほいるやき', 'main', 'easy'
  where not exists (select 1 from recipes where scope='master' and name = '鮭のホイル焼き')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('鮭','枚',2::numeric,'切り身'), ('玉ねぎ','個',0.5::numeric,null), ('にんじん','個',0.5::numeric,null), ('キャベツ','g',100::numeric,null), ('バター','g',20::numeric,null), ('酒','大さじ',2::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('レモン','個',0.5::numeric,null), ('小ねぎ',null,null::numeric,'適量'), ('塩',null,null::numeric,'適量'), ('こしょう',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where normalized_name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'野菜を切る','玉ねぎは薄切り、にんじんは細切り、キャベツはざく切りにする。鮭は塩とこしょうを振る。',null), (2,'ホイルで包む','アルミホイルに野菜を敷き、鮭をのせて酒を振り、バターをのせてしっかり包む。','包み口をきっちり閉じると蒸気が逃げずふっくら仕上がる。'), (3,'焼く','フライパンに並べてふたをし、弱めの中火で12分ほど蒸し焼きにする。',null), (4,'仕上げる','ホイルを開けてしょうゆを回しかけ、小口切りの小ねぎとレモンのくし切りを添える。',null)) as v(step_number, title, description, tips);

commit;
