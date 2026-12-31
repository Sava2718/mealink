-- mealink 定番レシピ追加SQL 第2弾（2026-12-31、手順は自作。実行済み（2026-12-31、master 249→349、100件追加、材料967行・手順388行、欠け0件））
-- 冪等: 同名masterレシピがあればスキップ。servings=2、調味料も recipe_ingredients に含む
-- 先に 20261231_add_ingredients_bulk2.sql を実行すること。材料がマスタに無い場合は黙って落とさずエラーで止める
begin;

do $$
declare missing text;
begin
  select string_agg(n, ', ') into missing from unnest(array['あげ玉','あさり','あじ','いか','いくら','いわし','うどん','えのき','えび','お好みソース','かき','かつお','かつお節','かまぼこ','かれい','きくらげ','きゅうり','くるみ','こしょう','こんにゃく','ごぼう','ごまだれ','ごま油','さつまいも','さつま揚げ','さといも','さば','さやいんげん','しいたけ','ししとう','しじみ','しめじ','しょうが','しょうゆ','しらたき','じゃがいも','すりごま','たくあん','たけのこ','たこ','たら','たらこ','だしの素','ちくわ','なす','にんじん','にんにく','ねりからし','はちみつ','はまぐり','はんぺん','ほうれん草','ほたて','まぐろ','みつば','みょうが','みりん','めんつゆ','もち','もち米','もやし','ゆず','ゆずこしょう','れんこん','わかめ','わさび','アスパラガス','ウインナー','オイスターソース','オリーブオイル','カシューナッツ','カニカマ','カレールー','カレー粉','キムチ','キャベツ','グリーンピース','ケチャップ','コチュジャン','コンソメ','ゴーヤ','サムジャン','サラダ油','サンチュ','シュウマイの皮','スイートチリソース','ターメリック','デミグラスソース','トマト','トマト缶','ナツメグ','ナンプラー','ニラ','バゲット','バジル','バター','バニラエッセンス','パクチー','パスタ','パセリ','パプリカ','パン粉','ピザ生地','ピザ用チーズ','ピーナッツ','ピーマン','フォー','ブロッコリー','ベビーリーフ','ベーコン','ホワイトソース','ポン酢','マッシュルーム','マヨネーズ','ミニトマト','ミートソース','メンマ','モッツァレラチーズ','ヨーグルト','ライスペーパー','ラザニア','ラー油','レタス','レモン','レモン汁','上新粉','中濃ソース','中華麺','乾燥バジル','卵','合いびき肉','味噌','唐辛子','塩','大根','天ぷら粉','小ねぎ','小松菜','小豆','小麦粉','干ししいたけ','昆布','春菊','春雨','木綿豆腐','栗','梅干し','水菜','油揚げ','海苔','焼き豆腐','焼き豚','焼肉のたれ','片栗粉','牛もも肉','牛ステーキ肉','牛乳','牛切り落とし','玉ねぎ','甜麺醤','生クリーム','白ごま','白ワイン','白玉粉','白菜','砂糖','米','粉チーズ','粒マスタード','紅生姜','絹さや','絹豆腐','練乳','花椒','菜の花','豚こま切れ肉','豚ひき肉','豚バラ肉','豚ロース','赤ワイン','酒','酢','長ねぎ','長芋','青じそ','青のり','食パン','高野豆腐','鮭','鯛','鶏がらスープの素','鶏ひき肉','鶏むね肉','鶏もも肉','鶏手羽先','黒こしょう','黒ごま']) n
  where not exists (select 1 from public.ingredients i where i.scope='master' and i.status='active' and i.normalized_name = lower(n));
  if missing is not null then raise exception '食材マスタに無い材料: %', missing; end if;
end $$;

-- 1. アジフライ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'アジフライ','ふっくらした身と軽い衣がおいしい定食の定番',25,2,'japanese','master','あじふらい','main','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = 'アジフライ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('あじ','尾',2::numeric,'背開き'), ('キャベツ','玉',0.1::numeric,null), ('レモン','個',0.5::numeric,null), ('卵','個',1::numeric,null), ('こしょう',null,null::numeric,'適量'), ('サラダ油',null,null::numeric,'揚げ油'), ('パン粉','g',40::numeric,null), ('中濃ソース',null,null::numeric,'適量'), ('塩',null,null::numeric,'適量'), ('小麦粉','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','背開きにしたあじに塩をふって5分置き、出てきた水気をふき取ってこしょうをふる。キャベツは千切りにする。','水気をふくと臭みが抜ける'), (2,'衣をつける','小麦粉、溶いた卵、パン粉の順に衣をつける。',null), (3,'揚げる','180℃に熱したサラダ油で、上下を返しながら3〜4分揚げる。',null), (4,'仕上げ','油を切ってキャベツと盛り、くし形に切ったレモンと中濃ソースを添える。',null)) as v(step_number, title, description, tips);

-- 2. いわしの梅煮
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'いわしの梅煮','梅干しの酸味でさっぱり食べられる青魚の煮物',30,2,'japanese','master','いわしのうめに','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'いわしの梅煮')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('いわし','尾',4::numeric,null), ('しょうが','かけ',1::numeric,null), ('梅干し','個',2::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('みりん','大さじ',2::numeric,null), ('砂糖','大さじ',1::numeric,null), ('酒','大さじ',4::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','いわしは頭と内臓を取り、腹の中を洗って水気をふく。しょうがは薄切りにする。',null), (2,'煮汁を煮立てる','フライパンに水200ml、酒、みりん、しょうゆ、砂糖、しょうがを入れて煮立てる。',null), (3,'煮る','いわしを重ならないように並べ、梅干しを軽くつぶして加える。落としぶたをして弱めの中火で15分煮る。','梅干しが青魚の臭みをやわらげる'), (4,'仕上げ','落としぶたを取り、煮汁をかけながらとろみが出るまで煮詰める。',null)) as v(step_number, title, description, tips);

-- 3. エビフライ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'エビフライ','ぷりぷりのえびを手作りタルタルソースで味わうごちそう',30,2,'western','master','えびふらい','main','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = 'エビフライ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('えび','g',200::numeric,'殻付き大6〜8尾'), ('卵','個',2::numeric,'衣用1個とソース用1個'), ('玉ねぎ','個',0.125::numeric,null), ('こしょう',null,null::numeric,'適量'), ('サラダ油',null,null::numeric,'揚げ油'), ('パン粉','g',40::numeric,null), ('マヨネーズ','大さじ',3::numeric,null), ('レモン汁','小さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('小麦粉','大さじ',2::numeric,null), ('酒','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'えびの下ごしらえ','えびは尾を残して殻と背わたを取り、尾の先を切って水気をしごき出す。腹側に浅く切り込みを入れてまっすぐに伸ばし、酒、塩、こしょうをふる。','尾の水気を出すと油はねを防げる'), (2,'タルタルソースを作る','卵1個は固ゆでにして刻み、みじん切りにして水にさらした玉ねぎ、マヨネーズ、レモン汁と混ぜる。',null), (3,'衣をつける','えびの水気をふき、小麦粉、溶いた卵1個、パン粉の順に衣をつける。',null), (4,'揚げる','180℃に熱したサラダ油で2〜3分、中まで火を通して揚げ、タルタルソースを添える。',null)) as v(step_number, title, description, tips);

-- 4. おでん
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'おでん','だしの染みた大根と練り物を味わう冬の定番',80,2,'japanese','master','おでん','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'おでん')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('こんにゃく','枚',1::numeric,null), ('さつま揚げ','袋',1::numeric,null), ('じゃがいも','個',2::numeric,null), ('ちくわ','本',2::numeric,null), ('はんぺん','枚',1::numeric,null), ('卵','個',2::numeric,null), ('大根','本',0.33::numeric,null), ('昆布','g',5::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('だしの素','小さじ',2::numeric,null), ('ねりからし',null,null::numeric,'適量'), ('みりん','大さじ',2::numeric,null), ('塩','小さじ',0.5::numeric,null), ('酒','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','大根は3cm厚さの輪切りにして皮を厚めにむき、竹串が通るまで20分ほど下ゆでする。卵は固ゆでにして殻をむき、こんにゃくは三角に切って下ゆでする。さつま揚げは熱湯をかけて油を抜く。',null), (2,'だしを作る','鍋に水1.2L、昆布、だしの素、しょうゆ、みりん、酒、塩を入れて温める。',null), (3,'煮る','大根、卵、こんにゃく、皮をむいたじゃがいもを入れて弱火で30分煮、ちくわとさつま揚げを加えてさらに15分煮る。','一度冷ますと味がよく染み込む'), (4,'仕上げ','食べやすく切ったはんぺんを加えて2〜3分温め、ねりからしを添える。',null)) as v(step_number, title, description, tips);

-- 5. かきフライ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'かきフライ','外はカリッと中はとろりとした冬のごちそうフライ',25,2,'japanese','master','かきふらい','main','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = 'かきフライ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('かき','パック',1::numeric,'加熱用'), ('キャベツ','玉',0.1::numeric,null), ('レモン','個',0.5::numeric,null), ('卵','個',1::numeric,null), ('こしょう',null,null::numeric,'適量'), ('サラダ油',null,null::numeric,'揚げ油'), ('パン粉','g',40::numeric,null), ('塩',null,null::numeric,'適量'), ('小麦粉','大さじ',2::numeric,null), ('片栗粉','大さじ',1::numeric,'洗う用')) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','かきは片栗粉と少量の水でやさしくもみ、水を替えて汚れが出なくなるまで洗い、水気をしっかりふく。キャベツは千切りにする。','片栗粉が汚れを吸着する'), (2,'衣をつける','塩とこしょうを軽くふり、小麦粉、溶いた卵、パン粉の順に衣をつける。',null), (3,'揚げる','180℃に熱したサラダ油で4分ほど、中心まで十分に火が通るまで揚げる。',null), (4,'仕上げ','油を切ってキャベツと盛り、くし形に切ったレモンを添える。',null)) as v(step_number, title, description, tips);

-- 6. かつおのたたき
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'かつおのたたき','表面を香ばしく焼き、薬味たっぷりで味わう一皿',15,2,'japanese','master','かつおのたたき','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'かつおのたたき')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('かつお','g',250::numeric,'刺身用のさく'), ('しょうが','かけ',1::numeric,null), ('にんにく','かけ',1::numeric,null), ('みょうが','個',1::numeric,null), ('小ねぎ','束',0.25::numeric,null), ('青じそ','枚',4::numeric,null), ('サラダ油','小さじ',1::numeric,null), ('ポン酢','大さじ',3::numeric,null), ('塩','小さじ',0.5::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'薬味を用意する','みょうがと青じそは細切り、小ねぎは小口切り、しょうがはすりおろし、にんにくは薄切りにする。',null), (2,'表面を焼く','かつおに塩をふる。フライパンにサラダ油を強火で熱し、皮目から焼いて、各面を10〜20秒ずつ色が変わるまで焼く。',null), (3,'冷やす','すぐに氷水に取って粗熱を取り、水気をしっかりふく。','長く浸けると水っぽくなるので短時間で引き上げる'), (4,'仕上げ','1cm厚さに切って薬味をのせ、ポン酢をかける。',null)) as v(step_number, title, description, tips);

-- 7. かれいの煮付け
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'かれいの煮付け','ふっくらした白身に甘辛い煮汁をからめた煮魚',20,2,'japanese','master','かれいのにつけ','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'かれいの煮付け')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('かれい','切れ',2::numeric,null), ('しょうが','かけ',1::numeric,null), ('しょうゆ','大さじ',2.5::numeric,null), ('みりん','大さじ',3::numeric,null), ('砂糖','大さじ',1::numeric,null), ('酒','大さじ',4::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','かれいは皮目に十字の切り込みを入れ、熱湯を回しかけてから冷水でぬめりを洗い、水気をふく。しょうがは薄切りにする。',null), (2,'煮汁を煮立てる','フライパンに水150ml、酒、みりん、しょうゆ、砂糖、しょうがを入れて煮立てる。',null), (3,'煮る','皮目を上にしてかれいを並べ、煮汁をかけてから落としぶたをし、中火で8〜10分煮る。','煮汁が沸いてから入れると臭みが出にくい'), (4,'仕上げ','落としぶたを取り、煮汁をかけながら少しとろみがつくまで煮詰める。',null)) as v(step_number, title, description, tips);

-- 8. ゴーヤチャンプルー
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ゴーヤチャンプルー','ほろ苦いゴーヤと豆腐、卵を炒め合わせた沖縄の家庭料理',25,2,'japanese','master','ごーやちゃんぷるー','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'ゴーヤチャンプルー')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('かつお節',null,null::numeric,'適量'), ('ゴーヤ','本',1::numeric,null), ('卵','個',2::numeric,null), ('木綿豆腐','丁',1::numeric,null), ('豚バラ肉','g',120::numeric,null), ('こしょう',null,null::numeric,'適量'), ('ごま油','大さじ',1::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('だしの素','小さじ',0.5::numeric,null), ('塩','小さじ',0.5::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','ゴーヤは縦半分に切って種とわたを取り、薄切りにして塩をまぶし、10分置いて水気をしぼる。木綿豆腐はペーパーで包んで水切りする。','塩もみで苦みがやわらぐ'), (2,'豆腐を焼く','フライパンにごま油を熱し、大きめにちぎった豆腐を焼き色がつくまで焼いて取り出す。',null), (3,'炒める','食べやすく切った豚バラ肉を炒め、色が変わったらゴーヤを加えて2〜3分炒める。',null), (4,'仕上げ','豆腐を戻してしょうゆ、だしの素、こしょうで調味し、溶いた卵を回し入れて大きく混ぜ、かつお節をかける。',null)) as v(step_number, title, description, tips);

-- 9. さばの塩焼き
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'さばの塩焼き','皮はパリッと身はふっくらの焼き魚の定番',25,2,'japanese','master','さばのしおやき','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'さばの塩焼き')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('さば','尾',1::numeric,'三枚おろし'), ('レモン','個',0.5::numeric,null), ('大根','本',0.1::numeric,null), ('しょうゆ',null,null::numeric,'適量'), ('塩','小さじ',0.5::numeric,null), ('酒','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','さばは食べやすく切って皮目に浅く切り込みを入れ、酒と塩をふって10分置く。',null), (2,'水気をふく','表面に出た水気をペーパーでしっかりふき取る。','臭みが取れて皮がパリッと焼ける'), (3,'焼く','温めた魚焼きグリルで、上下を返しながら8〜10分、中まで火を通す。',null), (4,'仕上げ','器に盛り、大根おろしとくし形に切ったレモンを添え、しょうゆをたらす。',null)) as v(step_number, title, description, tips);

-- 10. しゃぶしゃぶ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'しゃぶしゃぶ','薄切り肉と野菜を昆布だしにくぐらせてさっぱり味わう鍋',45,2,'japanese','master','しゃぶしゃぶ','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'しゃぶしゃぶ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('えのき','袋',1::numeric,null), ('昆布','g',5::numeric,null), ('水菜','束',0.5::numeric,null), ('白菜','玉',0.1::numeric,null), ('絹豆腐','丁',1::numeric,null), ('豚ロース','g',300::numeric,'しゃぶしゃぶ用'), ('長ねぎ','本',1::numeric,null), ('ごまだれ',null,null::numeric,'適量'), ('ポン酢',null,null::numeric,'適量'), ('酒','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'だしを用意する','鍋に水1Lと昆布を入れて30分ほど置き、弱火にかけて沸騰直前に昆布を取り出し、酒を加える。',null), (2,'下ごしらえ','白菜と水菜はざく切り、長ねぎは斜め薄切り、えのきは石づきを落としてほぐし、絹豆腐は食べやすく切る。',null), (3,'煮る','だしを沸かし、火の通りにくい野菜と豆腐から入れて煮る。',null), (4,'肉をくぐらせる','豚肉を1枚ずつ広げて入れ、赤い部分がなくなるまで火を通し、ポン酢やごまだれで食べる。','静かに沸く程度の火加減にすると肉がやわらかい')) as v(step_number, title, description, tips);

-- 11. すき焼き
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'すき焼き','牛肉と野菜を甘辛い割り下で煮る特別な日の鍋料理',30,2,'japanese','master','すきやき','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'すき焼き')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('しいたけ','個',4::numeric,null), ('しらたき','袋',1::numeric,null), ('卵','個',2::numeric,null), ('春菊','束',0.5::numeric,null), ('焼き豆腐','丁',1::numeric,null), ('牛切り落とし','g',300::numeric,null), ('白菜','玉',0.1::numeric,null), ('長ねぎ','本',1::numeric,null), ('サラダ油','小さじ',1::numeric,null), ('しょうゆ','大さじ',5::numeric,null), ('みりん','大さじ',5::numeric,null), ('砂糖','大さじ',3::numeric,null), ('酒','大さじ',4::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','しらたきは下ゆでして食べやすく切る。焼き豆腐は一口大、長ねぎは斜め切り、白菜と春菊はざく切りにし、しいたけは軸を取る。',null), (2,'割り下を作る','しょうゆ、みりん、酒、砂糖、水100mlを小鍋でひと煮立ちさせる。',null), (3,'肉を焼く','鍋にサラダ油を熱して長ねぎと牛肉の一部をさっと焼き、割り下を少し加えてからめる。',null), (4,'煮る','残りの割り下と具材を加えて火が通るまで煮、溶いた卵につけて食べる。','春菊は煮すぎないよう最後に加える')) as v(step_number, title, description, tips);

-- 12. チキンカツ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'チキンカツ','むね肉でもしっとり仕上がる家計にやさしい揚げ物',30,2,'japanese','master','ちきんかつ','main','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = 'チキンカツ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('レタス','玉',0.1::numeric,null), ('卵','個',1::numeric,null), ('鶏むね肉','g',300::numeric,null), ('こしょう',null,null::numeric,'適量'), ('サラダ油',null,null::numeric,'揚げ油'), ('パン粉','g',40::numeric,null), ('中濃ソース',null,null::numeric,'適量'), ('塩',null,null::numeric,'適量'), ('小麦粉','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','鶏むね肉は厚い部分を開いて1.5cmほどの均一な厚さにし、塩とこしょうをふる。','厚さをそろえると火の通りが均一になる'), (2,'衣をつける','小麦粉、溶いた卵、パン粉の順に衣をつける。',null), (3,'揚げる','170℃に熱したサラダ油で、上下を返しながら6〜7分、中心まで火が通るまで揚げる。',null), (4,'仕上げ','油を切って食べやすく切り、ちぎったレタスと盛って中濃ソースをかける。',null)) as v(step_number, title, description, tips);

-- 13. つくね
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'つくね','ふんわり焼いて甘辛だれをからめた鶏ひき肉のおかず',25,2,'japanese','master','つくね','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'つくね')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('しょうが','かけ',1::numeric,null), ('卵','個',1::numeric,null), ('長ねぎ','本',0.5::numeric,null), ('鶏ひき肉','g',250::numeric,null), ('サラダ油','小さじ',1::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('みりん','大さじ',2::numeric,null), ('塩','小さじ',0.25::numeric,null), ('片栗粉','大さじ',1::numeric,null), ('砂糖','大さじ',1::numeric,null), ('酒','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'たねを作る','長ねぎはみじん切り、しょうがはすりおろす。鶏ひき肉に塩を加えて練り、長ねぎ、しょうが、卵、片栗粉を加えてよく混ぜる。',null), (2,'焼く','フライパンにサラダ油を熱し、たねをスプーンで8等分に落として形を整える。両面に焼き色をつけ、ふたをして弱火で5分ほど中心まで蒸し焼きにする。','たねがやわらかいのでスプーンで落とすと楽に成形できる'), (3,'仕上げ','しょうゆ、みりん、酒、砂糖を加え、照りが出るまで煮からめる。',null)) as v(step_number, title, description, tips);

-- 14. とんかつ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'とんかつ','サクサクの衣でジューシーに揚げた定食の定番おかず',30,2,'japanese','master','とんかつ','main','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = 'とんかつ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('キャベツ','玉',0.1::numeric,null), ('卵','個',1::numeric,null), ('豚ロース','g',240::numeric,'とんかつ用2枚'), ('こしょう',null,null::numeric,'適量'), ('サラダ油',null,null::numeric,'揚げ油'), ('パン粉','g',40::numeric,null), ('中濃ソース',null,null::numeric,'適量'), ('塩',null,null::numeric,'適量'), ('小麦粉','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','豚ロースは赤身と脂身の間の筋に数か所切り込みを入れ、両面に塩とこしょうをふる。キャベツは千切りにする。','筋を切ると揚げたときに反り返らない'), (2,'衣をつける','小麦粉、溶いた卵、パン粉の順に衣をつけ、軽く押さえてなじませる。',null), (3,'揚げる','170℃に熱したサラダ油に入れ、途中で上下を返しながら5〜6分、中心まで火が通るまで揚げる。',null), (4,'仕上げ','油を切って2〜3分休ませ、食べやすく切ってキャベツと盛り、中濃ソースをかける。',null)) as v(step_number, title, description, tips);

-- 15. ポテトコロッケ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ポテトコロッケ','ほくほくのじゃがいもとひき肉を包んだ昔ながらのコロッケ',50,2,'japanese','master','ぽてところっけ','main','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = 'ポテトコロッケ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('じゃがいも','個',3::numeric,null), ('卵','個',1::numeric,null), ('合いびき肉','g',100::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('こしょう',null,null::numeric,'適量'), ('サラダ油',null,null::numeric,'炒め用と揚げ油'), ('パン粉','g',40::numeric,null), ('中濃ソース',null,null::numeric,'適量'), ('塩','小さじ',0.33::numeric,null), ('小麦粉','大さじ',2::numeric,null), ('砂糖','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'じゃがいもをゆでる','じゃがいもは皮をむいて一口大に切り、水から竹串がすっと通るまでゆでる。湯を捨てて火にかけ、水分を飛ばしてつぶす。',null), (2,'具を炒める','フライパンにサラダ油少々を熱し、みじん切りの玉ねぎと合いびき肉を火が通るまで炒め、塩、こしょう、砂糖で味をつける。',null), (3,'成形する','じゃがいもに具を混ぜて粗熱を取り、6等分して小判形にまとめ、小麦粉、溶いた卵、パン粉の順に衣をつける。','しっかり冷ますと揚げている間に破裂しにくい'), (4,'揚げる','180℃に熱したサラダ油で、両面がきつね色になるまで3〜4分揚げ、中濃ソースを添える。',null)) as v(step_number, title, description, tips);

-- 16. メンチカツ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'メンチカツ','切ると肉汁があふれるボリューム満点のひき肉フライ',40,2,'japanese','master','めんちかつ','main','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = 'メンチカツ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('卵','個',2::numeric,'たねと衣に1個ずつ'), ('合いびき肉','g',250::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('こしょう',null,null::numeric,'適量'), ('サラダ油',null,null::numeric,'揚げ油'), ('ナツメグ',null,null::numeric,'適量'), ('パン粉','g',60::numeric,'たね用10gと衣用50g'), ('中濃ソース',null,null::numeric,'適量'), ('塩','小さじ',0.33::numeric,null), ('小麦粉','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'たねを作る','玉ねぎはみじん切りにする。合いびき肉に塩を加えて粘りが出るまで練り、玉ねぎ、卵1個、パン粉10g、こしょう、ナツメグを加えて混ぜる。',null), (2,'成形する','4等分して空気を抜きながら小判形にまとめ、冷蔵庫で10分ほど冷やす。','冷やすと形がくずれにくい'), (3,'衣をつける','小麦粉、溶いた卵1個、残りのパン粉の順に衣をつける。',null), (4,'揚げる','170℃に熱したサラダ油で、上下を返しながら7〜8分、中心まで火が通るまで揚げる。中濃ソースを添える。',null)) as v(step_number, title, description, tips);

-- 17. 天ぷら
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '天ぷら','えびと野菜をからりと揚げた和食の代表料理',35,2,'japanese','master','てんぷら','main','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = '天ぷら')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('えび','g',120::numeric,'殻付き4〜6尾'), ('さつまいも','本',0.5::numeric,null), ('ししとう','袋',0.5::numeric,null), ('なす','本',1::numeric,null), ('大根','本',0.1::numeric,null), ('天ぷら粉','g',100::numeric,null), ('青じそ','枚',4::numeric,null), ('サラダ油',null,null::numeric,'揚げ油'), ('めんつゆ',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','えびは尾を残して殻と背わたを取り、尾の先を切って水気をしごき出し、腹側に切り込みを入れて伸ばす。なすは縦4つ、さつまいもは1cm厚さに切り、ししとうは竹串で穴をあける。','ししとうは穴をあけないと破裂することがある'), (2,'衣を作る','天ぷら粉を袋の表示量の冷水で、粉が少し残る程度にさっくり溶く。',null), (3,'揚げる','具材の水気をふいて衣をつけ、サラダ油で揚げる。さつまいもは170℃で4〜5分、なすとししとう、青じそは170℃でさっと、えびは180℃で2〜3分が目安。',null), (4,'仕上げ','油を切って盛り、表示どおりに薄めためんつゆと大根おろしを添える。',null)) as v(step_number, title, description, tips);

-- 18. 寄せ鍋
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '寄せ鍋','魚介と鶏肉、野菜のうま味が溶け込んだ具だくさん鍋',30,2,'japanese','master','よせなべ','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '寄せ鍋')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('えび','g',80::numeric,'殻付き4尾'), ('しいたけ','個',4::numeric,null), ('たら','切れ',2::numeric,null), ('春菊','束',0.5::numeric,null), ('木綿豆腐','丁',0.5::numeric,null), ('白菜','玉',0.1::numeric,null), ('長ねぎ','本',1::numeric,null), ('鶏もも肉','g',150::numeric,null), ('しょうゆ','大さじ',3::numeric,null), ('だしの素','小さじ',2::numeric,null), ('みりん','大さじ',3::numeric,null), ('塩','小さじ',0.25::numeric,null), ('酒','大さじ',3::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','たらと鶏もも肉は一口大に切り、えびは背わたを取る。白菜と春菊はざく切り、長ねぎは斜め切り、木綿豆腐は食べやすく切り、しいたけは軸を取る。','たらは熱湯をさっとかけると臭みが取れる'), (2,'つゆを作る','鍋に水800ml、だしの素、しょうゆ、みりん、酒、塩を入れて煮立てる。',null), (3,'煮る','鶏もも肉と白菜の芯を入れて5分煮、たら、えび、長ねぎ、しいたけ、豆腐を加えて5〜6分、全体に火が通るまで煮る。',null), (4,'仕上げ','白菜の葉と春菊を加え、しんなりしたらできあがり。',null)) as v(step_number, title, description, tips);

-- 19. 鮭のちゃんちゃん焼き
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鮭のちゃんちゃん焼き','鮭と野菜を甘いみそとバターで蒸し焼きにする北海道の郷土料理',25,2,'japanese','master','さけのちゃんちゃんやき','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '鮭のちゃんちゃん焼き')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('キャベツ','玉',0.2::numeric,null), ('しめじ','パック',0.5::numeric,null), ('にんじん','本',0.33::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('鮭','切れ',2::numeric,'生鮭'), ('こしょう',null,null::numeric,'適量'), ('サラダ油','小さじ',1::numeric,null), ('バター','g',20::numeric,null), ('みりん','大さじ',1::numeric,null), ('味噌','大さじ',2.5::numeric,null), ('塩',null,null::numeric,'適量'), ('砂糖','大さじ',1::numeric,null), ('酒','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','鮭に塩とこしょうをふる。キャベツはざく切り、玉ねぎは薄切り、にんじんは短冊切りにし、しめじはほぐす。味噌、酒、みりん、砂糖を混ぜておく。',null), (2,'鮭を焼く','フライパンにサラダ油を熱し、鮭の両面に焼き色をつける。',null), (3,'蒸し焼きにする','鮭の周りに野菜としめじを入れて合わせみそを回しかけ、ふたをして弱めの中火で8〜10分蒸し焼きにする。',null), (4,'仕上げ','バターをのせて溶かし、鮭をほぐしながら全体を混ぜる。',null)) as v(step_number, title, description, tips);

-- 20. アクアパッツァ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'アクアパッツァ','白身魚とあさりのうま味をトマトと煮たイタリアの魚料理',25,2,'italian','master','あくあぱっつぁ','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'アクアパッツァ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('あさり','g',200::numeric,'砂抜き済み'), ('にんにく','かけ',1::numeric,null), ('パセリ',null,null::numeric,'適量'), ('ミニトマト','パック',0.5::numeric,null), ('鯛','切れ',2::numeric,null), ('オリーブオイル','大さじ',3::numeric,null), ('塩','小さじ',0.33::numeric,null), ('白ワイン','ml',100::numeric,null), ('黒こしょう',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','鯛は塩をふって10分置き、水気をふく。あさりは殻をこすり合わせて洗い、にんにくはつぶす。',null), (2,'鯛を焼く','フライパンにオリーブオイル大さじ2とにんにくを入れて弱火で香りを出し、中火にして鯛を皮目から焼き、両面に焼き色をつける。',null), (3,'蒸し煮にする','あさり、ミニトマト、白ワイン、水100mlを加え、ふたをして中火で5〜6分、あさりの口が開くまで煮る。','口が開かないあさりは取り除く'), (4,'仕上げ','ふたを取って煮汁をかけながら軽く煮詰め、残りのオリーブオイル、黒こしょう、刻んだパセリをふる。',null)) as v(step_number, title, description, tips);

-- 21. アスパラの肉巻き
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'アスパラの肉巻き','シャキッとしたアスパラを豚肉で巻いた甘辛おかず',20,2,'japanese','master','あすぱらのにくまき','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'アスパラの肉巻き')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('アスパラガス','束',1::numeric,null), ('豚バラ肉','g',160::numeric,'薄切り'), ('こしょう',null,null::numeric,'適量'), ('サラダ油','小さじ',1::numeric,null), ('しょうゆ','大さじ',1.5::numeric,null), ('みりん','大さじ',1.5::numeric,null), ('塩',null,null::numeric,'適量'), ('小麦粉','大さじ',1::numeric,null), ('砂糖','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','アスパラガスは根元の固い皮をむき、長さを半分に切る。',null), (2,'巻く','豚バラ肉に塩とこしょうをふり、アスパラガスに斜めに巻きつけて小麦粉を薄くまぶす。',null), (3,'焼く','フライパンにサラダ油を熱し、巻き終わりを下にして焼く。転がしながら全体に焼き色をつけ、ふたをして弱火で2〜3分、中まで火を通す。','巻き終わりから焼くとほどけない'), (4,'仕上げ','余分な脂をふき取り、しょうゆ、みりん、砂糖を加えて照りよくからめる。',null)) as v(step_number, title, description, tips);

-- 22. エビマヨ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'エビマヨ','ぷりっと揚げたえびに甘めのマヨソースをからめた人気おかず',25,2,'chinese','master','えびまよ','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'エビマヨ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('えび','g',200::numeric,null), ('レタス','玉',0.1::numeric,null), ('練乳','g',15::numeric,null), ('ケチャップ','大さじ',1::numeric,null), ('こしょう',null,null::numeric,'適量'), ('サラダ油',null,null::numeric,'揚げ油'), ('マヨネーズ','大さじ',4::numeric,null), ('レモン汁','小さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('片栗粉','大さじ',4::numeric,null), ('酒','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','えびは殻と背わたを取って洗い、水気をふいて塩、こしょう、酒をもみ込む。',null), (2,'ソースを作る','大きめのボウルにマヨネーズ、ケチャップ、練乳、レモン汁を混ぜておく。',null), (3,'揚げる','えびに片栗粉をまぶし、180℃に熱したサラダ油で2分ほど、中まで火を通してカリッと揚げる。',null), (4,'仕上げ','油を切ったえびをソースに加えてからめ、レタスを敷いた器に盛る。','熱いうちにからめるとソースがなじむ')) as v(step_number, title, description, tips);

-- 23. お好み焼き
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'お好み焼き','キャベツたっぷりでふんわり焼き上げる関西の粉もの',25,2,'japanese','master','おこのみやき','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'お好み焼き')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('あげ玉','g',15::numeric,null), ('かつお節',null,null::numeric,'適量'), ('キャベツ','玉',0.25::numeric,null), ('卵','個',2::numeric,null), ('紅生姜','g',15::numeric,null), ('豚バラ肉','g',120::numeric,'薄切り'), ('長芋','本',0.1::numeric,null), ('青のり',null,null::numeric,'適量'), ('お好みソース',null,null::numeric,'適量'), ('サラダ油','大さじ',1::numeric,null), ('だしの素','小さじ',0.5::numeric,null), ('マヨネーズ',null,null::numeric,'適量'), ('小麦粉','g',100::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'生地を作る','小麦粉、水100ml、だしの素、すりおろした長芋を混ぜる。キャベツは粗めのみじん切りにする。',null), (2,'混ぜる','生地にキャベツ、卵、あげ玉、紅生姜を加え、空気を含ませるようにさっくり混ぜる。','焼く直前に混ぜるとふんわり仕上がる'), (3,'焼く','フライパンにサラダ油を熱し、生地の半量を2cm厚さに広げて豚バラ肉をのせる。中火で5分焼いて返し、ふたをして弱めの中火で6〜7分、中まで火を通す。残りも同じように焼く。',null), (4,'仕上げ','お好みソースとマヨネーズをかけ、青のりとかつお節をふる。',null)) as v(step_number, title, description, tips);

-- 24. かに玉
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'かに玉','ふんわり卵に甘酢あんをかけた手軽な中華おかず',20,2,'chinese','master','かにたま','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'かに玉')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('カニカマ','パック',1::numeric,null), ('しいたけ','個',2::numeric,null), ('卵','個',4::numeric,null), ('長ねぎ','本',0.5::numeric,null), ('サラダ油','大さじ',2::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('塩','小さじ',0.25::numeric,null), ('片栗粉','大さじ',1::numeric,null), ('砂糖','大さじ',1::numeric,null), ('酢','大さじ',1::numeric,null), ('鶏がらスープの素','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','カニカマはほぐし、長ねぎは斜め薄切り、しいたけは薄切りにする。卵は溶いて塩を混ぜる。',null), (2,'具を炒める','フライパンにサラダ油大さじ1を熱して長ねぎとしいたけを炒め、カニカマとともに卵液に加える。',null), (3,'焼く','残りのサラダ油を強火で熱して卵液を一気に流し、大きく混ぜて半熟になったら丸く整え、両面を焼く。','油をよく熱するとふんわり仕上がる'), (4,'あんを作る','小鍋に水150ml、鶏がらスープの素、しょうゆ、酢、砂糖、片栗粉を入れてよく混ぜ、混ぜながら火にかけてとろみをつけ、卵にかける。',null)) as v(step_number, title, description, tips);

-- 25. シュウマイ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'シュウマイ','玉ねぎの甘みと豚肉のうま味が詰まった蒸し料理',40,2,'chinese','master','しゅうまい','main','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = 'シュウマイ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('キャベツ','玉',0.1::numeric,null), ('グリーンピース','g',20::numeric,null), ('シュウマイの皮','枚',20::numeric,null), ('しょうが','かけ',1::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('豚ひき肉','g',250::numeric,null), ('ごま油','大さじ',1::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('ねりからし',null,null::numeric,'適量'), ('塩','小さじ',0.25::numeric,null), ('片栗粉','大さじ',2::numeric,null), ('砂糖','小さじ',1::numeric,null), ('酒','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'たねを作る','玉ねぎはみじん切りにして片栗粉をまぶす。豚ひき肉に塩、しょうゆ、酒、砂糖、ごま油、すりおろしたしょうがを加えて粘りが出るまで練り、玉ねぎを混ぜる。','玉ねぎに片栗粉をまぶすと水っぽくならない'), (2,'包む','シュウマイの皮にたねをのせ、親指と人さし指で作った輪に押し込むように包み、グリーンピースをのせる。',null), (3,'蒸す','蒸し器にちぎったキャベツを敷いてシュウマイを並べ、蒸気の上がった状態で12〜13分、中まで火が通るまで蒸す。',null), (4,'仕上げ','キャベツと一緒に盛り、ねりからしを添える。',null)) as v(step_number, title, description, tips);

-- 26. スパニッシュオムレツ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'スパニッシュオムレツ','じゃがいもがごろごろ入った厚焼きのスペイン風オムレツ',30,2,'western','master','すぱにっしゅおむれつ','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'スパニッシュオムレツ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('じゃがいも','個',2::numeric,null), ('パプリカ','個',0.5::numeric,null), ('ベーコン','枚',3::numeric,null), ('卵','個',4::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('オリーブオイル','大さじ',3::numeric,null), ('ケチャップ',null,null::numeric,'適量'), ('こしょう',null,null::numeric,'適量'), ('塩','小さじ',0.33::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','じゃがいもは薄いいちょう切りにして水にさらし、水気をふく。玉ねぎは薄切り、パプリカは1cm角、ベーコンは1cm幅に切る。',null), (2,'具を炒める','小さめのフライパンにオリーブオイル大さじ2を熱し、じゃがいもと玉ねぎを弱めの中火でやわらかくなるまで炒め、ベーコンとパプリカを加えて炒める。',null), (3,'混ぜる','溶いた卵に塩とこしょうを混ぜ、炒めた具を加える。',null), (4,'焼く','フライパンに残りのオリーブオイルを熱して卵液を流し、大きく混ぜて半熟になったらふたをして弱火で5分焼く。皿をかぶせて返し、さらに3〜4分焼いて中まで火を通し、ケチャップを添える。','皿やふたを使うときれいに返せる')) as v(step_number, title, description, tips);

-- 27. たこ焼き
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'たこ焼き','外はカリッと中はとろとろに焼き上げる大阪名物',40,2,'japanese','master','たこやき','main','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = 'たこ焼き')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('あげ玉','g',20::numeric,null), ('かつお節',null,null::numeric,'適量'), ('たこ','g',120::numeric,'ゆでたもの'), ('卵','個',2::numeric,null), ('小ねぎ','束',0.5::numeric,null), ('紅生姜','g',20::numeric,null), ('青のり',null,null::numeric,'適量'), ('お好みソース',null,null::numeric,'適量'), ('サラダ油','大さじ',2::numeric,null), ('しょうゆ','小さじ',1::numeric,null), ('だしの素','小さじ',1::numeric,null), ('マヨネーズ',null,null::numeric,'適量'), ('小麦粉','g',120::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'生地を作る','溶いた卵に水400ml、だしの素、しょうゆを混ぜ、小麦粉に少しずつ加えてだまがなくなるまで混ぜる。',null), (2,'具を切る','たこは1.5cm角に切り、小ねぎは小口切り、紅生姜は刻む。',null), (3,'焼く','よく熱したたこ焼き器にサラダ油を多めに塗り、生地を流してたこ、小ねぎ、あげ玉、紅生姜を入れる。','油をしっかりなじませると外側がカリッと焼ける'), (4,'返して仕上げる','縁が固まったら竹串で切り分け、はみ出た生地を中に入れながら丸く返し、転がして全体をこんがり焼く。お好みソース、マヨネーズ、青のり、かつお節をかける。',null)) as v(step_number, title, description, tips);

-- 28. タンドリーチキン
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'タンドリーチキン','ヨーグルトとスパイスに漬けて香ばしく焼くインド風チキン',40,2,'other','master','たんどりーちきん','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'タンドリーチキン')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('しょうが','かけ',1::numeric,null), ('にんにく','かけ',1::numeric,null), ('ヨーグルト','g',100::numeric,null), ('レモン','個',0.5::numeric,null), ('鶏もも肉','g',300::numeric,null), ('カレー粉','大さじ',1::numeric,null), ('ケチャップ','大さじ',1::numeric,null), ('サラダ油','小さじ',1::numeric,null), ('塩','小さじ',0.75::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','鶏もも肉は大きめの一口大に切り、フォークで数か所刺す。',null), (2,'漬ける','ヨーグルト、カレー粉、ケチャップ、すりおろしたにんにくとしょうが、塩を混ぜ、鶏肉を加えてもみ込み、冷蔵庫で15分以上置く。','一晩漬けるとさらにやわらかくなる'), (3,'焼く','漬けだれを軽くぬぐい、サラダ油を塗った天板に並べ、220℃に予熱したオーブンで15〜18分、中まで火が通るまで焼く。',null), (4,'仕上げ','器に盛り、くし形に切ったレモンを添える。',null)) as v(step_number, title, description, tips);

-- 29. チキンのクリーム煮
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'チキンのクリーム煮','やわらかい鶏肉ときのこをまろやかなソースで煮た一皿',30,2,'western','master','ちきんのくりーむに','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'チキンのクリーム煮')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('しめじ','パック',1::numeric,null), ('ほうれん草','束',0.5::numeric,null), ('牛乳','ml',250::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('生クリーム','ml',50::numeric,null), ('鶏もも肉','g',300::numeric,null), ('こしょう',null,null::numeric,'適量'), ('コンソメ','小さじ',1::numeric,null), ('バター','g',20::numeric,null), ('塩','小さじ',0.25::numeric,null), ('小麦粉','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','鶏もも肉は一口大に切り、塩とこしょうをふって小麦粉大さじ1をまぶす。玉ねぎは薄切りにし、しめじはほぐす。ほうれん草は下ゆでして3cm長さに切る。',null), (2,'炒める','フライパンにバターを溶かし、鶏肉を皮目から焼いて両面に焼き色をつけ、玉ねぎとしめじを加えて炒める。',null), (3,'煮る','残りの小麦粉をふり入れて粉気がなくなるまで炒め、牛乳を少しずつ加えて混ぜる。コンソメを加え、弱火で8分ほど煮て鶏肉に火を通す。','牛乳は少しずつ加えるとだまにならない'), (4,'仕上げ','生クリームとほうれん草を加えて温める。',null)) as v(step_number, title, description, tips);

-- 30. ビーフステーキ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ビーフステーキ','表面を香ばしく焼き、肉汁を閉じ込めたごちそう',30,2,'western','master','びーふすてーき','main','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = 'ビーフステーキ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('にんにく','かけ',1::numeric,null), ('ベビーリーフ','袋',0.5::numeric,null), ('牛ステーキ肉','枚',2::numeric,null), ('赤ワイン','ml',50::numeric,null), ('サラダ油','大さじ',1::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('バター','g',15::numeric,null), ('塩','小さじ',0.5::numeric,null), ('黒こしょう',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','牛肉は焼く20分前に冷蔵庫から出して筋を切り、焼く直前に塩と黒こしょうをふる。にんにくは薄切りにする。','塩を早くふると水分が出てしまう'), (2,'焼く','フライパンにサラダ油とにんにくを入れて弱火で香りを出し、色づいたら取り出す。強火にして牛肉を1分半焼き、返して中火で1〜2分、好みの加減まで焼く。',null), (3,'休ませる','肉をアルミホイルで包み、5分ほど休ませる。','休ませると肉汁が落ち着く'), (4,'ソースを作る','フライパンに赤ワインを入れて煮詰め、しょうゆとバターを加えて溶かす。肉にかけ、にんにくとベビーリーフを添える。',null)) as v(step_number, title, description, tips);

-- 31. ビーフストロガノフ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ビーフストロガノフ','牛肉ときのこをサワークリーム風味のソースで煮たロシア料理',30,2,'western','master','びーふすとろがのふ','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'ビーフストロガノフ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('マッシュルーム','パック',1::numeric,null), ('牛切り落とし','g',200::numeric,null), ('玉ねぎ','個',1::numeric,null), ('生クリーム','ml',100::numeric,null), ('米','合',1::numeric,null), ('赤ワイン','ml',50::numeric,null), ('こしょう',null,null::numeric,'適量'), ('デミグラスソース','缶',0.5::numeric,null), ('バター','g',20::numeric,null), ('レモン汁','小さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('小麦粉','大さじ',1.5::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','米は炊いておく。玉ねぎとマッシュルームは薄切りにする。牛肉に塩とこしょうをふり、小麦粉をまぶす。',null), (2,'炒める','フライパンにバターの半量を溶かし、牛肉をさっと炒めて取り出す。残りのバターで玉ねぎをしんなりするまで炒め、マッシュルームを加える。',null), (3,'煮る','赤ワインを加えて煮立て、デミグラスソースと水100mlを加えて弱めの中火で8分煮る。',null), (4,'仕上げ','牛肉を戻して生クリームを加え、温まったらレモン汁、塩、こしょうで味をととのえ、ごはんに添える。','生クリームにレモン汁を合わせるとサワークリームのような酸味になる')) as v(step_number, title, description, tips);

-- 32. ピーマンの肉詰め
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ピーマンの肉詰め','甘辛いたれをからめたごはんが進むひき肉のおかず',30,2,'japanese','master','ぴーまんのにくづめ','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'ピーマンの肉詰め')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('ピーマン','個',5::numeric,null), ('卵','個',1::numeric,null), ('合いびき肉','g',200::numeric,null), ('玉ねぎ','個',0.25::numeric,null), ('ケチャップ','大さじ',2::numeric,null), ('こしょう',null,null::numeric,'適量'), ('サラダ油','大さじ',1::numeric,null), ('パン粉','大さじ',3::numeric,null), ('中濃ソース','大さじ',1::numeric,null), ('塩','小さじ',0.25::numeric,null), ('小麦粉','大さじ',1::numeric,null), ('酒','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'たねを作る','玉ねぎはみじん切りにする。合いびき肉に塩を加えて練り、玉ねぎ、パン粉、卵、こしょうを加えて混ぜる。',null), (2,'詰める','ピーマンは縦半分に切って種を取り、内側に小麦粉をふってたねを詰める。','小麦粉が接着剤になり肉がはがれにくい'), (3,'焼く','フライパンにサラダ油を熱し、肉の面を下にして中火で3分焼く。返して酒を加え、ふたをして弱火で6〜7分、中まで火を通す。',null), (4,'仕上げ','ケチャップと中濃ソースを加えて全体にからめる。',null)) as v(step_number, title, description, tips);

-- 33. マルゲリータピザ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'マルゲリータピザ','トマトとモッツァレラ、バジルで作るシンプルなピザ',25,2,'italian','master','まるげりーたぴざ','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'マルゲリータピザ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('トマト缶','缶',0.25::numeric,null), ('にんにく','かけ',0.5::numeric,null), ('バジル','パック',0.5::numeric,null), ('ピザ生地','枚',1::numeric,null), ('モッツァレラチーズ','g',100::numeric,null), ('オリーブオイル','大さじ',1.5::numeric,null), ('塩','小さじ',0.25::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'ソースを作る','つぶしたトマト缶にすりおろしたにんにく、塩、オリーブオイル大さじ0.5を混ぜる。オーブンは天板ごと250℃に予熱する。',null), (2,'具をのせる','ピザ生地にソースを塗り、水気をふいてちぎったモッツァレラチーズを散らす。','チーズの水気を取ると生地がべたつかない'), (3,'焼く','熱した天板にのせ、250℃のオーブンで8〜10分、縁がこんがりするまで焼く。',null), (4,'仕上げ','バジルをのせ、残りのオリーブオイルを回しかける。',null)) as v(step_number, title, description, tips);

-- 34. よだれ鶏
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'よだれ鶏','しっとりゆでた鶏に香味たっぷりの辛いたれをかけた四川料理',35,2,'chinese','master','よだれどり','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'よだれ鶏')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('きゅうり','本',1::numeric,null), ('しょうが','かけ',2::numeric,null), ('にんにく','かけ',1::numeric,null), ('パクチー','束',0.5::numeric,null), ('ピーナッツ','g',15::numeric,null), ('長ねぎ','本',1::numeric,null), ('鶏むね肉','g',300::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('ラー油','大さじ',1::numeric,null), ('塩','小さじ',0.5::numeric,null), ('砂糖','大さじ',1::numeric,null), ('花椒',null,null::numeric,'適量'), ('酒','大さじ',2::numeric,null), ('酢','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'鶏をゆでる','鶏むね肉は厚い部分を開いて塩をすり込む。鍋に水1L、酒、長ねぎの青い部分、薄切りのしょうが1かけを入れて沸かし、鶏肉を入れて弱火で10分ゆでる。',null), (2,'余熱で火を通す','火を止めてふたをし、15分ほど置く。厚い部分を切って赤みが残っていれば、さらにゆでて中まで火を通す。','余熱を使うとしっとり仕上がる'), (3,'たれを作る','長ねぎの白い部分、残りのしょうが、にんにくをみじん切りにし、しょうゆ、酢、砂糖、ラー油、花椒と混ぜる。',null), (4,'仕上げ','細切りのきゅうりを敷いて薄切りの鶏肉を盛り、たれをかけ、砕いたピーナッツと刻んだパクチーを散らす。',null)) as v(step_number, title, description, tips);

-- 35. ラザニア
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ラザニア','ミートソースとホワイトソースを重ねて焼く濃厚なオーブン料理',60,2,'western','master','らざにあ','main','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = 'ラザニア')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('パセリ',null,null::numeric,'適量'), ('ピザ用チーズ','g',80::numeric,null), ('ラザニア','枚',6::numeric,null), ('牛乳','ml',50::numeric,null), ('粉チーズ','g',10::numeric,null), ('バター','g',5::numeric,null), ('ホワイトソース','缶',1::numeric,null), ('ミートソース','缶',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','ラザニアは袋の表示どおりにゆでて水気を切る。ホワイトソースは牛乳を混ぜてのばす。オーブンは200℃に予熱する。',null), (2,'重ねる','耐熱皿にバターを塗り、ミートソース、ラザニア、ホワイトソース、ピザ用チーズの順に3回重ねる。','一番下にソースを敷くと皿にくっつかない'), (3,'焼く','粉チーズをふり、200℃のオーブンで20〜25分、表面がこんがりするまで焼く。',null), (4,'仕上げ','5分ほど置いて落ち着かせ、刻んだパセリをふって切り分ける。',null)) as v(step_number, title, description, tips);

-- 36. 冷しゃぶサラダ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '冷しゃぶサラダ','さっとゆでた豚肉と生野菜をさっぱり食べる夏の主菜',15,2,'japanese','master','れいしゃぶさらだ','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '冷しゃぶサラダ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('きゅうり','本',1::numeric,null), ('トマト','個',1::numeric,null), ('レタス','玉',0.25::numeric,null), ('豚ロース','g',200::numeric,'しゃぶしゃぶ用'), ('ごま油','小さじ',1::numeric,null), ('ポン酢','大さじ',3::numeric,null), ('白ごま','小さじ',1::numeric,null), ('酒','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'野菜を切る','レタスは食べやすくちぎり、きゅうりは細切り、トマトはくし形に切る。',null), (2,'肉をゆでる','鍋に湯を沸かして酒を加え、弱火にして豚肉を1枚ずつ広げて入れ、赤い部分がなくなるまで火を通す。','沸騰させない湯でゆでるとやわらかい'), (3,'冷ます','豚肉をざるに上げて粗熱を取り、水気を切る。','冷水に長く浸けると脂が固まって口当たりが悪くなる'), (4,'仕上げ','野菜と豚肉を盛り、ポン酢とごま油を混ぜてかけ、白ごまをふる。',null)) as v(step_number, title, description, tips);

-- 37. 手羽先の唐揚げ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '手羽先の唐揚げ','甘辛だれとこしょうをきかせた名古屋風の手羽先',35,2,'japanese','master','てばさきのからあげ','main','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = '手羽先の唐揚げ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('にんにく','かけ',1::numeric,null), ('鶏手羽先','本',8::numeric,null), ('こしょう',null,null::numeric,'適量'), ('サラダ油',null,null::numeric,'揚げ油'), ('しょうゆ','大さじ',2::numeric,null), ('みりん','大さじ',2::numeric,null), ('塩','小さじ',0.25::numeric,null), ('片栗粉','大さじ',3::numeric,null), ('白ごま','大さじ',1::numeric,null), ('砂糖','大さじ',1::numeric,null), ('酒','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','手羽先は骨に沿って切り込みを入れ、水気をふいて塩をふり、片栗粉をまぶす。',null), (2,'たれを作る','小鍋にしょうゆ、みりん、酒、砂糖、すりおろしたにんにくを入れ、軽くとろみがつくまで煮詰める。',null), (3,'揚げる','160℃に熱したサラダ油で8分ほど揚げて取り出し、180℃に上げて1〜2分、カリッとするまで二度揚げする。','二度揚げすると皮がパリッとする'), (4,'仕上げ','熱いうちにたれをからめ、こしょうを多めにふって白ごまを散らす。',null)) as v(step_number, title, description, tips);

-- 38. 水炊き
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '水炊き','鶏のうま味が溶けた白いだしをポン酢で味わう博多の鍋',50,2,'japanese','master','みずたき','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '水炊き')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('キャベツ','玉',0.2::numeric,null), ('しいたけ','個',4::numeric,null), ('木綿豆腐','丁',0.5::numeric,null), ('長ねぎ','本',1::numeric,null), ('鶏もも肉','g',250::numeric,null), ('鶏手羽先','本',4::numeric,null), ('ポン酢',null,null::numeric,'適量'), ('ゆずこしょう',null,null::numeric,'適量'), ('塩','小さじ',0.5::numeric,null), ('酒','ml',100::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','鶏もも肉は一口大に切り、手羽先は骨に沿って切り込みを入れる。キャベツはざく切り、長ねぎは斜め切り、木綿豆腐は食べやすく切り、しいたけは軸を取る。',null), (2,'だしを取る','鍋に水1Lと酒、手羽先を入れて煮立て、あくを取りながら弱めの中火で25分煮る。','手羽先の骨からうま味が出る'), (3,'鶏肉を煮る','塩と鶏もも肉を加え、中まで火が通るまで7〜8分煮る。',null), (4,'仕上げ','野菜としいたけ、豆腐を加えて煮、ポン酢とゆずこしょうで食べる。',null)) as v(step_number, title, description, tips);

-- 39. 湯豆腐
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '湯豆腐','昆布だしで静かに温めた豆腐を薬味で味わう鍋',45,2,'japanese','master','ゆどうふ','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '湯豆腐')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('かつお節',null,null::numeric,'適量'), ('しょうが','かけ',1::numeric,null), ('昆布','g',10::numeric,null), ('白菜','玉',0.1::numeric,null), ('絹豆腐','丁',2::numeric,null), ('長ねぎ','本',0.5::numeric,null), ('ポン酢',null,null::numeric,'適量'), ('酒','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'だしを用意する','土鍋に水800mlと昆布を入れて30分ほど置く。',null), (2,'下ごしらえ','絹豆腐は大きめに切り、白菜はざく切りにする。長ねぎは小口切り、しょうがはすりおろして薬味にする。',null), (3,'煮る','鍋に酒と白菜を加えて弱めの中火にかけ、白菜がやわらかくなったら豆腐を入れて、ゆらゆら動くまで温める。','煮立たせるとすが入って固くなる'), (4,'仕上げ','豆腐を器に取り、薬味とかつお節、ポン酢で食べる。',null)) as v(step_number, title, description, tips);

-- 40. 煮込みハンバーグ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '煮込みハンバーグ','デミグラスソースでじっくり煮てふっくら仕上げるハンバーグ',45,2,'western','master','にこみはんばーぐ','main','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = '煮込みハンバーグ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('しめじ','パック',1::numeric,null), ('卵','個',1::numeric,null), ('合いびき肉','g',250::numeric,null), ('牛乳','ml',30::numeric,null), ('玉ねぎ','個',1::numeric,null), ('赤ワイン','ml',50::numeric,null), ('ケチャップ','大さじ',2::numeric,null), ('こしょう',null,null::numeric,'適量'), ('サラダ油','大さじ',1::numeric,null), ('デミグラスソース','缶',1::numeric,null), ('ナツメグ',null,null::numeric,'適量'), ('バター','g',10::numeric,null), ('パン粉','g',20::numeric,null), ('塩','小さじ',0.33::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'たねを作る','玉ねぎの半分はみじん切りにする。合いびき肉に塩を加えて練り、みじん切りの玉ねぎ、卵、牛乳に浸したパン粉、こしょう、ナツメグを混ぜて2等分し、空気を抜いて小判形にする。',null), (2,'焼く','フライパンにサラダ油を熱し、両面に焼き色をつけて取り出す。',null), (3,'ソースを作る','同じフライパンにバターを溶かして薄切りにした残りの玉ねぎとしめじを炒め、赤ワインを加えて煮立てる。デミグラスソース、ケチャップ、水100mlを加える。',null), (4,'煮込む','ハンバーグを戻し、ふたをして弱火で15分ほど、中心まで火が通るまで煮る。','焼き色をつけてから煮るとうま味が逃げない')) as v(step_number, title, description, tips);

-- 41. 白菜と豚バラのミルフィーユ鍋
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '白菜と豚バラのミルフィーユ鍋','白菜と豚バラを重ねて煮るだけの見た目も華やかな鍋',30,2,'japanese','master','はくさいとぶたばらのみるふぃーゆなべ','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '白菜と豚バラのミルフィーユ鍋')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('しょうが','かけ',1::numeric,null), ('白菜','玉',0.25::numeric,null), ('豚バラ肉','g',250::numeric,'薄切り'), ('しょうゆ','大さじ',1::numeric,null), ('だしの素','小さじ',2::numeric,null), ('ポン酢',null,null::numeric,'適量'), ('塩','小さじ',0.25::numeric,null), ('酒','大さじ',3::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'重ねる','白菜の葉と豚バラ肉を交互に3〜4段重ね、5cm幅に切る。しょうがは千切りにする。',null), (2,'鍋に詰める','切り口を上にして、鍋の外側から中心に向かってすき間なく詰め、しょうがを散らす。','ぎっしり詰めると煮てもくずれにくい'), (3,'煮る','水400ml、だしの素、酒、しょうゆ、塩を混ぜて注ぎ、ふたをして中火にかけ、沸いたら弱めの中火で15分ほど煮る。',null), (4,'仕上げ','豚肉に火が通り白菜がやわらかくなったら、好みでポン酢をつけて食べる。',null)) as v(step_number, title, description, tips);

-- 42. 豆腐ハンバーグ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '豆腐ハンバーグ','豆腐を加えてふんわり軽く仕上げた和風ハンバーグ',30,2,'japanese','master','とうふはんばーぐ','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '豆腐ハンバーグ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('卵','個',1::numeric,null), ('木綿豆腐','丁',0.5::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('青じそ','枚',2::numeric,null), ('鶏ひき肉','g',200::numeric,null), ('こしょう',null,null::numeric,'適量'), ('サラダ油','大さじ',1::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('パン粉','g',20::numeric,null), ('みりん','大さじ',2::numeric,null), ('塩','小さじ',0.33::numeric,null), ('酒','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','木綿豆腐はペーパーで包み、重しをして15分水切りする。玉ねぎはみじん切りにする。','水切りをしっかりすると形がくずれない'), (2,'たねを作る','鶏ひき肉に塩を加えて練り、豆腐、玉ねぎ、パン粉、卵、こしょうを加えてよく混ぜ、2等分して小判形にする。',null), (3,'焼く','フライパンにサラダ油を熱し、中火で両面に焼き色をつけ、ふたをして弱火で8分ほど、中心まで火を通す。',null), (4,'仕上げ','ハンバーグを器に取り、フライパンにしょうゆ、みりん、酒を入れて煮詰めてかけ、青じそを添える。',null)) as v(step_number, title, description, tips);

-- 43. 鶏肉とカシューナッツの炒め物
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鶏肉とカシューナッツの炒め物','香ばしいナッツと鶏肉をオイスターソースで炒めた中華の定番',25,2,'chinese','master','とりにくとかしゅーなっつのいためもの','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '鶏肉とカシューナッツの炒め物')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('カシューナッツ','g',60::numeric,null), ('しょうが','かけ',1::numeric,null), ('パプリカ','個',0.5::numeric,null), ('ピーマン','個',2::numeric,null), ('長ねぎ','本',0.5::numeric,null), ('鶏もも肉','g',250::numeric,null), ('オイスターソース','大さじ',1::numeric,null), ('サラダ油','大さじ',1::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('片栗粉','大さじ',1::numeric,null), ('砂糖','小さじ',1::numeric,null), ('酒','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','鶏もも肉は2cm角に切り、酒と塩をもみ込んで片栗粉をまぶす。ピーマンとパプリカは2cm角、長ねぎは1cm幅に切り、しょうがはみじん切りにする。',null), (2,'ナッツを炒る','フライパンでカシューナッツを弱火でから炒りし、薄く色づいたら取り出す。','焦げやすいので目を離さない'), (3,'炒める','サラダ油を熱して鶏肉を焼き、中まで火が通ったら長ねぎ、しょうが、ピーマン、パプリカを加えて強火で炒める。',null), (4,'仕上げ','オイスターソース、しょうゆ、砂糖を加えて炒め合わせ、カシューナッツを戻して混ぜる。',null)) as v(step_number, title, description, tips);

-- 44. サムギョプサル
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'サムギョプサル','こんがり焼いた厚切り豚バラを葉野菜で包む韓国の焼肉',25,2,'korean','master','さむぎょぷさる','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'サムギョプサル')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('キムチ','g',100::numeric,null), ('サンチュ','袋',1::numeric,null), ('にんにく','かけ',2::numeric,null), ('豚バラ肉','g',300::numeric,'厚切り'), ('長ねぎ','本',0.5::numeric,null), ('こしょう',null,null::numeric,'適量'), ('ごま油','大さじ',1::numeric,null), ('サムジャン','大さじ',2::numeric,null), ('塩','小さじ',0.25::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','豚バラ肉は8mmほどの厚さに切り、塩とこしょうをふる。にんにくは薄切りにする。',null), (2,'ねぎを和える','長ねぎは縦に細く切って水にさらし、水気を切ってごま油で和える。',null), (3,'焼く','フライパンを中火で熱して豚肉を並べ、出てくる脂をふき取りながら、両面がこんがりして中まで火が通るまで焼く。空いたところでキムチとにんにくも焼く。','脂をこまめにふくとカリッと焼ける'), (4,'包んで食べる','肉を食べやすく切り、サンチュに肉、ねぎ、キムチ、にんにく、サムジャンをのせて包む。',null)) as v(step_number, title, description, tips);

-- 45. スンドゥブチゲ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'スンドゥブチゲ','あさりと豚肉のうま味で豆腐を煮るピリ辛の韓国鍋',25,2,'korean','master','すんどぅぶちげ','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'スンドゥブチゲ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('あさり','g',200::numeric,'砂抜き済み'), ('キムチ','g',150::numeric,null), ('ニラ','束',0.5::numeric,null), ('にんにく','かけ',1::numeric,null), ('卵','個',2::numeric,null), ('絹豆腐','丁',1::numeric,null), ('豚バラ肉','g',100::numeric,null), ('長ねぎ','本',0.5::numeric,null), ('コチュジャン','大さじ',1.5::numeric,null), ('ごま油','大さじ',1::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('鶏がらスープの素','小さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','あさりは殻をこすり合わせて洗う。豚バラ肉は3cm幅、長ねぎは斜め切り、ニラは4cm長さに切り、にんにくはみじん切りにする。',null), (2,'炒める','鍋にごま油とにんにくを熱し、豚肉とキムチを炒めて肉の色を変える。','キムチを炒めるとうま味が深くなる'), (3,'煮る','水500ml、鶏がらスープの素、コチュジャン、しょうゆを加えて煮立て、あさりと長ねぎ、大きくすくった豆腐を加えて、あさりの口が開くまで煮る。',null), (4,'仕上げ','ニラを加えて卵を割り入れ、好みの固さまで火を通す。口が開かないあさりは取り除く。',null)) as v(step_number, title, description, tips);

-- 46. トマトと卵の炒め物
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'トマトと卵の炒め物','ふわふわ卵と甘酸っぱいトマトを合わせた手早い中華炒め',10,2,'chinese','master','とまととたまごのいためもの','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'トマトと卵の炒め物')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('トマト','個',2::numeric,null), ('卵','個',3::numeric,null), ('長ねぎ','本',0.25::numeric,null), ('こしょう',null,null::numeric,'適量'), ('ごま油','小さじ',1::numeric,null), ('サラダ油','大さじ',1::numeric,null), ('塩','小さじ',0.25::numeric,null), ('砂糖','小さじ',0.5::numeric,null), ('鶏がらスープの素','小さじ',0.5::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','トマトはくし形に切り、長ねぎはみじん切りにする。卵は溶いて塩とこしょうを混ぜる。',null), (2,'卵を炒める','フライパンにサラダ油を強火で熱し、卵液を流して大きく混ぜ、半熟で取り出す。','半熟で取り出すとふんわり仕上がる'), (3,'トマトを炒める','同じフライパンにごま油を足して長ねぎとトマトを炒め、角がくずれてきたら鶏がらスープの素と砂糖を加える。',null), (4,'仕上げ','卵を戻し、さっと混ぜ合わせて火を止める。',null)) as v(step_number, title, description, tips);

-- 47. ローストビーフ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ローストビーフ','しっとりとした赤身を薄く切って味わうおもてなし料理',90,2,'western','master','ろーすとびーふ','main','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = 'ローストビーフ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('にんにく','かけ',1::numeric,null), ('ベビーリーフ','袋',0.5::numeric,null), ('牛もも肉','g',400::numeric,'ブロック'), ('玉ねぎ','個',0.25::numeric,null), ('赤ワイン','ml',50::numeric,null), ('サラダ油','大さじ',1::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('みりん','大さじ',1::numeric,null), ('塩','小さじ',1::numeric,null), ('黒こしょう',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','牛もも肉は焼く30分以上前に冷蔵庫から出し、塩、黒こしょう、すりおろしたにんにくをすり込む。',null), (2,'焼き色をつける','フライパンにサラダ油を強火で熱し、全ての面を1分ずつ焼く。',null), (3,'オーブンで焼く','120℃に予熱したオーブンで40分ほど、肉の中心温度が63℃になるまで焼く。アルミホイルで包んで20分以上休ませる。','料理用温度計で中心を測ると失敗がなく安心'), (4,'仕上げ','フライパンにすりおろした玉ねぎ、赤ワイン、みりん、しょうゆを入れて煮詰めてソースにする。肉を薄く切ってベビーリーフと盛り、ソースをかける。',null)) as v(step_number, title, description, tips);

-- 48. 牛肉とブロッコリーのオイスターソース炒め
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '牛肉とブロッコリーのオイスターソース炒め','牛肉のうま味をブロッコリーにからめたごはんに合う炒め物',20,2,'chinese','master','ぎゅうにくとぶろっこりーのおいすたーそーすいため','main','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '牛肉とブロッコリーのオイスターソース炒め')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('しょうが','かけ',1::numeric,null), ('にんにく','かけ',1::numeric,null), ('ブロッコリー','株',0.5::numeric,null), ('牛切り落とし','g',200::numeric,null), ('オイスターソース','大さじ',1.5::numeric,null), ('サラダ油','大さじ',1::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('片栗粉','大さじ',1::numeric,null), ('砂糖','小さじ',1::numeric,null), ('酒','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','牛肉に酒、しょうゆ、片栗粉をもみ込む。ブロッコリーは小房に分け、にんにくとしょうがはみじん切りにする。',null), (2,'ブロッコリーを蒸す','フライパンにブロッコリーと水50mlを入れ、ふたをして2分蒸し焼きにして取り出す。','先に火を通しておくと色よく仕上がる'), (3,'炒める','水気をふいたフライパンにサラダ油、にんにく、しょうがを入れて香りを出し、牛肉をほぐしながら色が変わるまで炒める。',null), (4,'仕上げ','ブロッコリーを戻し、オイスターソースと砂糖を加えて強火でさっと炒め合わせる。',null)) as v(step_number, title, description, tips);

-- 49. ジェノベーゼ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ジェノベーゼ','バジルの香りとチーズのコクを楽しむ緑色のソースのパスタ',20,2,'italian','master','じぇのべーぜ','noodle','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'ジェノベーゼ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('カシューナッツ','g',25::numeric,null), ('さやいんげん','袋',0.5::numeric,null), ('じゃがいも','個',1::numeric,null), ('にんにく','かけ',0.5::numeric,null), ('バジル','パック',4::numeric,null), ('パスタ','g',200::numeric,null), ('粉チーズ','g',25::numeric,null), ('オリーブオイル','大さじ',5::numeric,null), ('塩','小さじ',0.25::numeric,'別にゆで湯用')) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'ソースを作る','バジルの葉、カシューナッツ、にんにく、粉チーズ、オリーブオイル、塩をミキサーにかけてペースト状にする。','ミキサーを長く回すと熱で色が悪くなるので手早くする'), (2,'下ごしらえ','じゃがいもは1cm角、さやいんげんは3cm長さに切る。',null), (3,'ゆでる','塩を加えた湯でパスタを表示どおりにゆで、ゆで上がりの7分前にじゃがいも、3分前にさやいんげんを加えて一緒にゆでる。',null), (4,'仕上げ','火を止めたボウルかフライパンで、湯を切ったパスタと具にソースとゆで汁大さじ2を加えて和える。',null)) as v(step_number, title, description, tips);

-- 50. ジャージャー麺
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ジャージャー麺','甘辛い肉みそときゅうりを混ぜて食べる汁なし麺',25,2,'chinese','master','じゃーじゃーめん','noodle','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'ジャージャー麺')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('きゅうり','本',1::numeric,null), ('しいたけ','個',2::numeric,null), ('しょうが','かけ',1::numeric,null), ('たけのこ','個',0.25::numeric,'ゆでたもの'), ('にんにく','かけ',1::numeric,null), ('中華麺','袋',2::numeric,null), ('豚ひき肉','g',200::numeric,null), ('長ねぎ','本',0.5::numeric,null), ('ごま油','大さじ',1::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('片栗粉','小さじ',2::numeric,null), ('甜麺醤','大さじ',3::numeric,null), ('砂糖','小さじ',1::numeric,null), ('酒','大さじ',2::numeric,null), ('鶏がらスープの素','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','たけのこ、しいたけ、長ねぎ、しょうが、にんにくはみじん切り、きゅうりは細切りにする。',null), (2,'肉みそを作る','フライパンにごま油を熱してしょうがとにんにくを炒め、豚ひき肉を加えて火が通るまで炒める。たけのこ、しいたけ、長ねぎを加えて炒める。','肉をしっかり炒めて脂を出すとコクが増す'), (3,'煮る','甜麺醤、しょうゆ、酒、砂糖、鶏がらスープの素、水150mlを加えて5分煮、同量の水で溶いた片栗粉でとろみをつける。',null), (4,'仕上げ','中華麺を表示どおりにゆでて冷水で洗い、水気を切って器に盛り、肉みそときゅうりをのせる。',null)) as v(step_number, title, description, tips);

-- 51. たらこパスタ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'たらこパスタ','たらことバターを和えるだけの和風パスタの定番',15,2,'japanese','master','たらこぱすた','noodle','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'たらこパスタ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('たらこ','腹',1::numeric,null), ('パスタ','g',200::numeric,null), ('海苔',null,null::numeric,'適量'), ('牛乳','ml',30::numeric,null), ('青じそ','枚',4::numeric,null), ('しょうゆ','小さじ',1::numeric,null), ('バター','g',25::numeric,null), ('レモン汁','小さじ',1::numeric,null), ('塩',null,null::numeric,'ゆで湯用')) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'ソースを作る','たらこは薄皮に切り込みを入れて中身をこそげ取り、大きめのボウルでやわらかくしたバター、牛乳、しょうゆ、レモン汁と混ぜる。',null), (2,'ゆでる','塩を加えた湯でパスタを表示どおりにゆで、湯を切る。',null), (3,'和える','熱いパスタをボウルに加えて手早く和える。固いときはゆで汁を少し加える。','火にかけずに和えるとたらこがぱさつかない'), (4,'仕上げ','器に盛り、細切りの青じそと刻んだ海苔をのせる。',null)) as v(step_number, title, description, tips);

-- 52. フォー
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'フォー','鶏のだしが染みるベトナムの米麺スープ',30,2,'ethnic','master','ふぉー','noodle','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'フォー')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('しょうが','かけ',1::numeric,null), ('パクチー','束',0.5::numeric,null), ('フォー','g',150::numeric,'乾麺'), ('もやし','袋',0.5::numeric,null), ('レモン','個',0.5::numeric,null), ('玉ねぎ','個',0.25::numeric,null), ('鶏むね肉','g',200::numeric,null), ('こしょう',null,null::numeric,'適量'), ('ナンプラー','大さじ',2::numeric,null), ('砂糖','小さじ',1::numeric,null), ('鶏がらスープの素','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','玉ねぎは薄切りにして水にさらし、しょうがは薄切り、パクチーはざく切りにする。鶏むね肉は厚い部分を開く。',null), (2,'スープを作る','鍋に水900mlとしょうがを入れて沸かし、鶏肉を入れて弱火で12分ほど、中まで火が通るまでゆでて取り出す。鶏がらスープの素、ナンプラー、砂糖を加える。',null), (3,'麺をゆでる','フォーを袋の表示どおりにゆで、もやしもさっとゆでて湯を切り、器に盛る。',null), (4,'仕上げ','熱いスープを注ぎ、ほぐした鶏肉、玉ねぎ、パクチーをのせ、こしょうをふってくし形に切ったレモンをしぼる。','レモンは食べる直前にしぼると香りが立つ')) as v(step_number, title, description, tips);

-- 53. ボンゴレビアンコ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ボンゴレビアンコ','あさりのうま味を白ワインで引き出した塩味のパスタ',20,2,'italian','master','ぼんごれびあんこ','noodle','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'ボンゴレビアンコ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('あさり','g',300::numeric,'砂抜き済み'), ('にんにく','かけ',1::numeric,null), ('パスタ','g',200::numeric,null), ('パセリ',null,null::numeric,'適量'), ('オリーブオイル','大さじ',3::numeric,null), ('唐辛子','g',0.5::numeric,null), ('塩',null,null::numeric,'ゆで湯用'), ('白ワイン','ml',80::numeric,null), ('黒こしょう',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','あさりは殻をこすり合わせて洗う。にんにくは薄切りにし、唐辛子は種を取る。パスタは塩を加えた湯で、表示より1分短くゆで始める。',null), (2,'あさりを蒸す','フライパンにオリーブオイル、にんにく、唐辛子を入れて弱火で香りを出し、あさりと白ワインを加えてふたをし、中火で口が開くまで蒸す。','口が開かないあさりは取り除く'), (3,'からめる','ゆで上がったパスタとゆで汁50mlを加え、フライパンをゆすってとろみが出るまで混ぜる。',null), (4,'仕上げ','刻んだパセリと黒こしょうをふる。',null)) as v(step_number, title, description, tips);

-- 54. 塩ラーメン
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '塩ラーメン','鶏と昆布のうま味を生かした澄んだスープのラーメン',20,2,'chinese','master','しおらーめん','noodle','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '塩ラーメン')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('メンマ','g',40::numeric,null), ('中華麺','袋',2::numeric,null), ('卵','個',1::numeric,null), ('昆布','g',3::numeric,null), ('海苔',null,null::numeric,'適量'), ('焼き豚','パック',0.5::numeric,null), ('長ねぎ','本',0.25::numeric,null), ('こしょう',null,null::numeric,'適量'), ('ごま油','小さじ',1::numeric,null), ('しょうゆ','小さじ',1::numeric,null), ('塩','小さじ',0.5::numeric,null), ('酒','大さじ',1::numeric,null), ('鶏がらスープの素','大さじ',1.5::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'具を用意する','卵は8分ゆでて冷水に取り、殻をむいて半分に切る。焼き豚は薄切り、長ねぎは小口切りにする。',null), (2,'スープを作る','鍋に水700ml、昆布、酒を入れて弱火でゆっくり温め、沸く直前に昆布を取り出す。鶏がらスープの素、塩、しょうゆを加えてひと煮立ちさせる。',null), (3,'麺をゆでる','中華麺を袋の表示どおりにゆで、湯をしっかり切る。','湯切りが甘いとスープが薄まる'), (4,'仕上げ','器にごま油とスープを入れて麺を加え、焼き豚、メンマ、長ねぎ、卵、海苔をのせてこしょうをふる。',null)) as v(step_number, title, description, tips);

-- 55. 月見うどん
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '月見うどん','卵を月に見立てて浮かべた温かいうどん',10,2,'japanese','master','つきみうどん','noodle','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '月見うどん')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('うどん','袋',2::numeric,null), ('かまぼこ','本',0.25::numeric,null), ('卵','個',2::numeric,null), ('海苔',null,null::numeric,'適量'), ('長ねぎ','本',0.25::numeric,null), ('めんつゆ',null,null::numeric,'表示の割合で薄める')) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'つゆを作る','めんつゆをかけつゆ用の表示どおりに水で薄め、鍋で温める。長ねぎは小口切り、かまぼこは薄切りにする。',null), (2,'うどんを温める','うどんを袋の表示どおりにゆで、湯を切って器に盛る。',null), (3,'仕上げ','熱いつゆを注ぎ、中央に卵を割り入れ、長ねぎ、かまぼこ、ちぎった海苔を添える。','つゆを熱々にすると白身がほんのり固まる')) as v(step_number, title, description, tips);

-- 56. 長崎ちゃんぽん
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '長崎ちゃんぽん','魚介と野菜をたっぷり煮込んだ白いスープの長崎名物',25,2,'japanese','master','ながさきちゃんぽん','noodle','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '長崎ちゃんぽん')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('いか','g',60::numeric,null), ('えび','g',60::numeric,'むき身'), ('かまぼこ','本',0.25::numeric,null), ('きくらげ','g',3::numeric,null), ('キャベツ','玉',0.15::numeric,null), ('にんじん','本',0.25::numeric,null), ('もやし','袋',0.5::numeric,null), ('中華麺','袋',2::numeric,null), ('牛乳','ml',200::numeric,null), ('豚バラ肉','g',80::numeric,null), ('こしょう',null,null::numeric,'適量'), ('サラダ油','大さじ',1::numeric,null), ('しょうゆ','小さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('鶏がらスープの素','大さじ',1.5::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','きくらげは水で戻して石づきを取る。豚バラ肉は3cm幅、キャベツはざく切り、にんじんは短冊切り、かまぼこは薄切り、いかは食べやすく切る。',null), (2,'炒める','深めのフライパンにサラダ油を強火で熱し、豚肉、えび、いかを炒め、色が変わったら野菜、きくらげ、かまぼこを加えて炒める。',null), (3,'スープを作る','水600mlと鶏がらスープの素を加えて煮立て、2〜3分煮て具に火を通す。牛乳、しょうゆ、塩、こしょうを加える。','牛乳を入れたら強く煮立てない'), (4,'仕上げ','袋の表示より1分短くゆでた中華麺を加え、1分ほど煮て器に盛る。',null)) as v(step_number, title, description, tips);

-- 57. いなり寿司
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'いなり寿司','甘辛く煮た油揚げに酢飯を詰めた行楽にも合う寿司',60,2,'japanese','master','いなりずし','rice','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = 'いなり寿司')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('油揚げ','枚',4::numeric,null), ('米','合',1::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('だしの素','小さじ',0.5::numeric,null), ('みりん','大さじ',1::numeric,null), ('塩','小さじ',0.33::numeric,null), ('白ごま','大さじ',1::numeric,null), ('砂糖','大さじ',4::numeric,null), ('酢','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'油揚げを開く','油揚げは箸を転がして半分に切り、袋状に開いて熱湯で2分ゆで、油を抜いて水気をしぼる。','箸を転がすと開きやすくなる'), (2,'油揚げを煮る','鍋に水200ml、だしの素、砂糖大さじ3、しょうゆ、みりんを煮立てて油揚げを入れ、落としぶたをして弱火で15分煮、そのまま冷ます。',null), (3,'酢飯を作る','炊いたごはんに酢、残りの砂糖、塩を混ぜて回しかけ、白ごまを加えて切るように混ぜて冷ます。',null), (4,'詰める','酢飯を8等分して軽くにぎり、汁気を軽くしぼった油揚げに詰めて口を折る。',null)) as v(step_number, title, description, tips);

-- 58. カオマンガイ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'カオマンガイ','鶏のうま味で炊いたごはんと蒸し鶏を味わうタイ料理',70,2,'ethnic','master','かおまんがい','rice','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'カオマンガイ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('きゅうり','本',0.5::numeric,null), ('しょうが','かけ',2::numeric,null), ('にんにく','かけ',1::numeric,null), ('パクチー','束',0.5::numeric,null), ('米','合',1::numeric,null), ('長ねぎ','本',0.5::numeric,null), ('鶏もも肉','g',300::numeric,null), ('しょうゆ','小さじ',1::numeric,null), ('ナンプラー','大さじ',1::numeric,null), ('レモン汁','大さじ',1::numeric,null), ('塩','小さじ',0.5::numeric,null), ('砂糖','小さじ',1::numeric,null), ('酒','大さじ',1::numeric,null), ('鶏がらスープの素','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','米は洗って30分浸水させ、水気を切る。鶏もも肉は厚みを均一に開き、塩と酒をもみ込む。',null), (2,'炊く','炊飯器に米と鶏がらスープの素を入れて1合の目盛りより少し少なめに水を加え、つぶしたにんにく、薄切りのしょうが1かけ、長ねぎの青い部分、鶏肉を皮目を上にしてのせて炊く。','鶏肉から水分が出るので水は控えめにする'), (3,'たれを作る','長ねぎの白い部分と残りのしょうがをみじん切りにし、ナンプラー、しょうゆ、砂糖、レモン汁と混ぜる。',null), (4,'仕上げ','鶏肉の中まで火が通っていることを確かめて切り分け、香味野菜を除いたごはんに盛る。きゅうりとパクチーを添えてたれをかける。',null)) as v(step_number, title, description, tips);

-- 59. カツカレー
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'カツカレー','揚げたてのとんかつをのせた食べごたえのあるカレー',50,2,'japanese','master','かつかれー','rice','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = 'カツカレー')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('じゃがいも','個',1::numeric,null), ('にんじん','本',0.5::numeric,null), ('卵','個',1::numeric,null), ('玉ねぎ','個',1::numeric,null), ('米','合',1.5::numeric,null), ('豚ロース','g',200::numeric,'とんかつ用2枚'), ('カレールー','g',50::numeric,null), ('こしょう',null,null::numeric,'適量'), ('サラダ油',null,null::numeric,'炒め用と揚げ油'), ('パン粉','g',40::numeric,null), ('塩',null,null::numeric,'適量'), ('小麦粉','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'カレーを作る','米は炊いておく。薄切りの玉ねぎ、一口大のにんじんとじゃがいもをサラダ油少々で炒め、水400mlを加えて15分煮る。火を止めてカレールーを溶かし、弱火で5分煮る。','ルーは火を止めて入れるとだまにならない'), (2,'衣をつける','豚ロースは筋を切って塩とこしょうをふり、小麦粉、溶いた卵、パン粉の順に衣をつける。',null), (3,'揚げる','170℃に熱したサラダ油で、上下を返しながら5〜6分、中心まで火が通るまで揚げる。',null), (4,'仕上げ','ごはんに食べやすく切ったカツをのせ、カレーをかける。',null)) as v(step_number, title, description, tips);

-- 60. キンパ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'キンパ','ごま油香るごはんで具をたっぷり巻いた韓国風のり巻き',50,2,'korean','master','きんぱ','rice','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = 'キンパ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('たくあん','本',0.25::numeric,null), ('にんじん','本',0.5::numeric,null), ('ほうれん草','束',0.5::numeric,null), ('卵','個',2::numeric,null), ('海苔','g',9::numeric,'全形3枚'), ('牛切り落とし','g',120::numeric,null), ('米','合',1.5::numeric,null), ('ごま油','大さじ',2::numeric,null), ('塩','小さじ',0.5::numeric,null), ('焼肉のたれ','大さじ',2::numeric,null), ('白ごま','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'ごはんを味つけする','炊きたてのごはんにごま油大さじ1、塩小さじ0.25、白ごまを混ぜて冷ます。',null), (2,'具を用意する','ほうれん草はゆでて水気をしぼり、ごま油小さじ1と塩少々で和える。細切りのにんじんは残りのごま油の半量で炒め、塩少々をふる。たくあんは棒状に切る。',null), (3,'卵と肉を焼く','溶いた卵は残りのごま油で厚めに焼いて棒状に切る。牛肉は焼肉のたれで汁気がなくなるまで炒める。',null), (4,'巻く','海苔の奥3cmを空けてごはんを薄く広げ、具を手前にのせてしっかり巻き、食べやすく切る。','包丁をぬらしながら切ると切り口がきれいになる')) as v(step_number, title, description, tips);

-- 61. さつまいもご飯
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'さつまいもご飯','さつまいもの甘みと塩気がちょうどよい秋の炊き込みごはん',75,2,'japanese','master','さつまいもごはん','rice','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'さつまいもご飯')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('さつまいも','本',0.5::numeric,null), ('米','合',1::numeric,null), ('塩','小さじ',0.33::numeric,null), ('酒','大さじ',1::numeric,null), ('黒ごま','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'米を準備する','米は洗って30分浸水させ、水気を切る。',null), (2,'下ごしらえ','さつまいもは皮つきのまま1.5cm角に切り、水に5分さらして水気を切る。','水にさらすと変色を防げる'), (3,'炊く','炊飯器に米、酒、塩を入れ、1合の目盛りまで水を加えて混ぜ、さつまいもをのせて普通に炊く。',null), (4,'仕上げ','10分蒸らしてさっくり混ぜ、黒ごまをふる。',null)) as v(step_number, title, description, tips);

-- 62. たけのこご飯
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'たけのこご飯','たけのこの歯ごたえと香りを楽しむ春の炊き込みごはん',75,2,'japanese','master','たけのこごはん','rice','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'たけのこご飯')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('たけのこ','個',0.5::numeric,'ゆでたもの'), ('みつば',null,null::numeric,'適量'), ('油揚げ','枚',0.5::numeric,null), ('米','合',1::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('だしの素','小さじ',0.5::numeric,null), ('みりん','大さじ',1::numeric,null), ('酒','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'米を準備する','米は洗って30分浸水させ、水気を切る。',null), (2,'下ごしらえ','ゆでたけのこは穂先をくし形、根元をいちょう切りにする。油揚げは熱湯をかけて油を抜き、細切りにする。',null), (3,'炊く','炊飯器に米、しょうゆ、みりん、酒、だしの素を入れ、1合の目盛りまで水を加えて混ぜる。たけのこと油揚げをのせて普通に炊く。',null), (4,'仕上げ','10分蒸らしてさっくり混ぜ、刻んだみつばを散らす。','みつばは食べる直前にのせると香りがよい')) as v(step_number, title, description, tips);

-- 63. ちらし寿司
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ちらし寿司','えびといくら、錦糸卵を彩りよくのせたお祝いの寿司',70,2,'japanese','master','ちらしずし','rice','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = 'ちらし寿司')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('いくら','パック',0.5::numeric,null), ('えび','g',100::numeric,null), ('にんじん','本',0.25::numeric,null), ('れんこん','節',0.5::numeric,null), ('卵','個',2::numeric,null), ('干ししいたけ','g',9::numeric,null), ('海苔',null,null::numeric,'適量'), ('米','合',1.5::numeric,null), ('絹さや','袋',0.5::numeric,null), ('サラダ油','小さじ',1::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('みりん','大さじ',1::numeric,null), ('塩','小さじ',0.75::numeric,null), ('砂糖','大さじ',3.5::numeric,null), ('酢','大さじ',4::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'酢飯を作る','米は少し固めに炊く。酢大さじ3、砂糖大さじ1.5、塩小さじ0.5を混ぜて熱いごはんに回しかけ、切るように混ぜて冷ます。',null), (2,'具を煮る','水200mlで戻した干ししいたけとにんじんを細かく切り、戻し汁、しょうゆ、みりん、砂糖大さじ1で汁気がなくなるまで煮る。',null), (3,'酢れんこんを作る','薄いいちょう切りのれんこんを3分ゆで、残りの酢と砂糖、塩少々に浸ける。えびと絹さやは塩ゆでし、えびは殻をむく。',null), (4,'仕上げ','溶いた卵をサラダ油で薄く焼いて細切りにする。酢飯に煮た具を混ぜて盛り、錦糸卵、えび、れんこん、絹さや、いくら、刻んだ海苔を散らす。','具の汁気を切ってから混ぜると酢飯がべたつかない')) as v(step_number, title, description, tips);

-- 64. パエリア
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'パエリア','魚介のうま味を米に吸わせてフライパンで炊くスペイン料理',45,2,'western','master','ぱえりあ','rice','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = 'パエリア')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('あさり','g',150::numeric,'砂抜き済み'), ('いか','g',80::numeric,null), ('えび','g',100::numeric,'殻付き'), ('トマト缶','缶',0.25::numeric,null), ('にんにく','かけ',1::numeric,null), ('パセリ',null,null::numeric,'適量'), ('パプリカ','個',0.5::numeric,null), ('レモン','個',0.5::numeric,null), ('玉ねぎ','個',0.25::numeric,null), ('米','合',1::numeric,'洗わずに使う'), ('オリーブオイル','大さじ',2::numeric,null), ('コンソメ','小さじ',1::numeric,null), ('ターメリック','小さじ',0.5::numeric,null), ('塩','小さじ',0.33::numeric,null), ('白ワイン','ml',50::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','えびは背わたを取り、いかは輪切りにする。玉ねぎとにんにくはみじん切り、パプリカは細切りにする。',null), (2,'魚介を蒸す','フライパンにオリーブオイル大さじ1を熱してえびといかをさっと焼き、あさりと白ワインを加えてふたをする。あさりの口が開いたら魚介と蒸し汁を分け、口が開かないあさりは取り除く。',null), (3,'米を炊く','残りのオリーブオイルでにんにくと玉ねぎを炒め、米を加えて透き通るまで炒める。トマト缶、蒸し汁と湯を合わせて300ml、コンソメ、ターメリック、塩を加えて平らにし、弱めの中火で12分煮る。','米を入れたあとは混ぜないと粘りが出ない'), (4,'仕上げ','パプリカと魚介をのせ、ふたをして弱火で8分炊き、火を止めて10分蒸らす。刻んだパセリとくし形に切ったレモンを添える。',null)) as v(step_number, title, description, tips);

-- 65. ロコモコ丼
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ロコモコ丼','ハンバーグと目玉焼きをごはんにのせたハワイの名物どんぶり',40,2,'western','master','ろこもこどん','rice','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'ロコモコ丼')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('トマト','個',0.5::numeric,null), ('レタス','玉',0.1::numeric,null), ('卵','個',3::numeric,'たね用1個と目玉焼き用2個'), ('合いびき肉','g',200::numeric,null), ('牛乳','ml',30::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('米','合',1::numeric,null), ('ケチャップ','大さじ',2::numeric,null), ('こしょう',null,null::numeric,'適量'), ('サラダ油','大さじ',1::numeric,null), ('デミグラスソース','缶',0.5::numeric,null), ('パン粉','g',15::numeric,null), ('塩','小さじ',0.25::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'たねを作る','米は炊いておく。玉ねぎはみじん切りにする。合いびき肉に塩を加えて練り、玉ねぎ、牛乳に浸したパン粉、卵1個、こしょうを混ぜて2等分し、小判形にする。',null), (2,'焼く','フライパンにサラダ油を熱し、両面に焼き色をつけ、ふたをして弱火で8分ほど、中まで火を通す。',null), (3,'ソースを作る','ハンバーグを取り出し、フライパンにデミグラスソース、ケチャップ、水50mlを加えて軽く煮詰める。','肉汁の残ったフライパンで作るとコクが出る'), (4,'仕上げ','別のフライパンで目玉焼きを2つ作る。ごはんにちぎったレタスと切ったトマト、ハンバーグ、目玉焼きをのせ、ソースをかける。',null)) as v(step_number, title, description, tips);

-- 66. 五目炊き込みご飯
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '五目炊き込みご飯','鶏肉と根菜、きのこのうま味を炊き込んだごはん',75,2,'japanese','master','ごもくたきこみごはん','rice','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '五目炊き込みご飯')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('ごぼう','本',0.25::numeric,null), ('こんにゃく','枚',0.2::numeric,null), ('しいたけ','個',2::numeric,null), ('にんじん','本',0.25::numeric,null), ('油揚げ','枚',0.5::numeric,null), ('米','合',1::numeric,null), ('鶏もも肉','g',80::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('だしの素','小さじ',0.5::numeric,null), ('みりん','大さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('酒','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'米を準備する','米は洗って30分浸水させ、ざるに上げて水気を切る。',null), (2,'下ごしらえ','鶏もも肉は1.5cm角、にんじん、しいたけ、油揚げ、下ゆでしたこんにゃくは細切りにする。ごぼうはささがきにして水にさらす。',null), (3,'炊く','炊飯器に米、しょうゆ、みりん、酒、だしの素、塩ひとつまみを入れ、1合の目盛りまで水を加えて混ぜる。具を上に広げてのせ、普通に炊く。','具は混ぜずに米の上にのせると米に芯が残らない'), (4,'仕上げ','炊き上がったら10分蒸らし、底からさっくり混ぜる。',null)) as v(step_number, title, description, tips);

-- 67. 卵がゆ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '卵がゆ','米からことこと炊いて卵でとじたやさしい味のおかゆ',60,2,'japanese','master','たまごがゆ','rice','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '卵がゆ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('卵','個',2::numeric,null), ('小ねぎ','束',0.1::numeric,null), ('梅干し','個',2::numeric,null), ('米','合',0.5::numeric,null), ('だしの素','小さじ',0.5::numeric,null), ('塩','小さじ',0.5::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'米を洗う','米は洗ってざるに上げ、水気を切る。',null), (2,'炊く','厚手の鍋に米、水700ml、だしの素を入れて中火にかけ、沸いたら底から一度混ぜ、ふたを少しずらして弱火で35〜40分炊く。','途中で混ぜすぎると粘りが出る'), (3,'卵でとじる','塩を加えて溶いた卵を回し入れ、ふたをして1〜2分、卵に火が通るまで蒸らす。',null), (4,'仕上げ','器に盛り、小口切りの小ねぎを散らして梅干しを添える。',null)) as v(step_number, title, description, tips);

-- 68. 手巻き寿司
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '手巻き寿司','好きな具を海苔で巻いて楽しむ食卓が華やぐ寿司',60,2,'japanese','master','てまきずし','rice','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '手巻き寿司')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('いか','g',60::numeric,'刺身用'), ('いくら','パック',0.5::numeric,null), ('カニカマ','パック',0.5::numeric,null), ('きゅうり','本',1::numeric,null), ('まぐろ','g',100::numeric,'刺身用'), ('卵','個',2::numeric,null), ('海苔','g',15::numeric,null), ('米','合',1.5::numeric,null), ('青じそ','枚',6::numeric,null), ('サラダ油','小さじ',1::numeric,null), ('しょうゆ',null,null::numeric,'適量'), ('わさび',null,null::numeric,'適量'), ('塩','小さじ',0.5::numeric,null), ('砂糖','大さじ',2::numeric,null), ('酢','大さじ',3::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'酢飯を作る','炊いたごはんに酢、砂糖大さじ1.5、塩を混ぜて回しかけ、切るように混ぜて人肌まで冷ます。',null), (2,'卵を焼く','溶いた卵に残りの砂糖を混ぜ、サラダ油を熱したフライパンで厚めに焼いて棒状に切る。',null), (3,'具を用意する','まぐろといかは棒状に、きゅうりは縦に細長く切り、カニカマはほぐす。海苔は4つに切る。','刺身は食べる直前まで冷蔵庫で冷やしておく'), (4,'巻く','海苔に酢飯を薄く広げ、青じそと好みの具、いくらをのせて巻き、わさびとしょうゆで食べる。',null)) as v(step_number, title, description, tips);

-- 69. 栗ご飯
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '栗ご飯','ほくほくの栗を炊き込んだ秋を代表するごはん',100,2,'japanese','master','くりごはん','rice','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = '栗ご飯')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('栗','個',8::numeric,null), ('米','合',1::numeric,null), ('塩','小さじ',0.33::numeric,null), ('酒','大さじ',1::numeric,null), ('黒ごま',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'栗をむく','栗は熱湯に20分ほど浸けて皮をやわらかくし、鬼皮と渋皮をむいて水にさらす。','底のざらざらした部分を切り落とすとむきやすい'), (2,'米を準備する','米は洗って30分浸水させ、水気を切る。',null), (3,'炊く','炊飯器に米、酒、塩を入れ、1合の目盛りまで水を加えて混ぜ、水気を切った栗をのせて普通に炊く。',null), (4,'仕上げ','10分蒸らして、栗をくずさないようにさっくり混ぜ、黒ごまをふる。',null)) as v(step_number, title, description, tips);

-- 70. 海鮮丼
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '海鮮丼','新鮮な刺身を酢飯に盛りつけたぜいたくなどんぶり',50,2,'japanese','master','かいせんどん','rice','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '海鮮丼')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('いくら','パック',0.5::numeric,null), ('きゅうり','本',0.5::numeric,null), ('ほたて','g',60::numeric,'刺身用'), ('まぐろ','g',100::numeric,'刺身用'), ('海苔',null,null::numeric,'適量'), ('米','合',1::numeric,null), ('青じそ','枚',4::numeric,null), ('しょうゆ','大さじ',1.5::numeric,null), ('みりん','大さじ',1::numeric,null), ('わさび',null,null::numeric,'適量'), ('塩','小さじ',0.33::numeric,null), ('砂糖','大さじ',1::numeric,null), ('酢','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'酢飯を作る','炊いたごはんに酢、砂糖、塩を混ぜて回しかけ、切るように混ぜて人肌まで冷ます。',null), (2,'たれを作る','みりんを小鍋か電子レンジで沸騰させてアルコールを飛ばし、冷ましてしょうゆと混ぜる。',null), (3,'具を切る','まぐろは一口大、ほたては厚みを半分に、きゅうりは細切りにする。','魚介は食べる直前まで冷やしておく'), (4,'盛り付け','酢飯に刻んだ海苔と青じそを敷き、まぐろ、ほたて、きゅうり、いくらを盛り、たれをかけてわさびを添える。',null)) as v(step_number, title, description, tips);

-- 71. 赤飯
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '赤飯','小豆の煮汁で色づけて炊くお祝いのもちもちごはん',100,2,'japanese','master','せきはん','rice','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = '赤飯')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('もち米','合',1::numeric,null), ('小豆','g',25::numeric,null), ('塩','小さじ',0.25::numeric,null), ('黒ごま','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'小豆をゆでる','小豆は洗って鍋に入れ、たっぷりの水で煮立てて一度湯を捨てる。水400mlを加え、弱火で30〜40分、少し固さが残るまでゆでる。','ゆですぎると炊くときに皮が破れる'), (2,'冷ます','小豆と煮汁を分け、煮汁は冷ましておく。',null), (3,'炊く','もち米を洗って水気を切り、炊飯器に入れる。小豆の煮汁をおこわの1合の目盛りまで注ぎ（足りなければ水を足す）、小豆をのせて炊く。',null), (4,'仕上げ','10分蒸らしてさっくり混ぜ、塩と黒ごまを混ぜてふる。',null)) as v(step_number, title, description, tips);

-- 72. ピザトースト
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ピザトースト','食パンで気軽に作る朝食やおやつにぴったりのトースト',15,2,'western','master','ぴざとーすと','breakfast','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'ピザトースト')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('ウインナー','本',2::numeric,null), ('ピーマン','個',1::numeric,null), ('ピザ用チーズ','g',60::numeric,null), ('玉ねぎ','個',0.125::numeric,null), ('食パン','枚',2::numeric,null), ('オリーブオイル','小さじ',1::numeric,null), ('ケチャップ','大さじ',2::numeric,null), ('乾燥バジル',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','ウインナーとピーマンは薄い輪切り、玉ねぎは薄切りにする。',null), (2,'塗る','食パンにオリーブオイルを塗り、ケチャップを広げて乾燥バジルをふる。','先に油を塗るとパンが水っぽくならない'), (3,'焼く','玉ねぎ、ウインナー、ピーマン、ピザ用チーズをのせ、オーブントースターでチーズが溶けて焼き色がつくまで5〜6分焼く。',null)) as v(step_number, title, description, tips);

-- 73. みたらし団子
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'みたらし団子','もちもちの団子に甘じょっぱいあんをからめた和菓子',30,2,'japanese','master','みたらしだんご','dessert','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'みたらし団子')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('しょうゆ','大さじ',1.5::numeric,null), ('みりん','大さじ',1::numeric,null), ('上新粉','g',60::numeric,null), ('片栗粉','大さじ',1::numeric,null), ('白玉粉','g',60::numeric,null), ('砂糖','大さじ',3::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'生地を作る','白玉粉に水60mlを加えて粒をつぶし、上新粉を混ぜる。残りの水30mlほどを少しずつ加え、耳たぶくらいの固さになるまでこねる。','水は生地の様子を見ながら加減する'), (2,'ゆでる','12等分して丸め、熱湯でゆで、浮いてからさらに2〜3分ゆでて冷水に取る。',null), (3,'あんを作る','小鍋に水100ml、砂糖、しょうゆ、みりん、片栗粉を入れてよく混ぜ、混ぜながら中火にかけて、煮立ってとろみと透明感が出るまで加熱する。',null), (4,'仕上げ','水気を切った団子を串に刺し、フライパンで軽く焼き色をつけてあんをかける。のどに詰まらないよう、よくかんで食べる。',null)) as v(step_number, title, description, tips);

-- 74. あさりの酒蒸し
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'あさりの酒蒸し','あさりのうま味を酒で引き出すおつまみの定番',10,2,'japanese','master','あさりのさかむし','side','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'あさりの酒蒸し')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('あさり','g',300::numeric,'砂抜き済み'), ('にんにく','かけ',1::numeric,null), ('小ねぎ','束',0.2::numeric,null), ('しょうゆ','小さじ',1::numeric,null), ('バター','g',10::numeric,null), ('酒','ml',100::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','砂抜きしたあさりは殻をこすり合わせて洗う。にんにくはみじん切り、小ねぎは小口切りにする。',null), (2,'蒸す','フライパンにあさり、にんにく、酒を入れてふたをし、中火で3〜5分、口が開くまで蒸す。','加熱しすぎると身が縮むので開いたらすぐ仕上げる'), (3,'仕上げ','口が開かないものを取り除き、バターとしょうゆを加えて混ぜ、小ねぎを散らす。',null)) as v(step_number, title, description, tips);

-- 75. カプレーゼ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'カプレーゼ','トマトとモッツァレラを重ねるだけの彩り鮮やかな前菜',10,2,'italian','master','かぷれーぜ','side','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'カプレーゼ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('トマト','個',2::numeric,null), ('バジル','パック',0.5::numeric,null), ('モッツァレラチーズ','g',100::numeric,null), ('オリーブオイル','大さじ',1.5::numeric,null), ('塩','小さじ',0.25::numeric,null), ('黒こしょう',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'切る','トマトとモッツァレラチーズは7mm厚さに切り、ペーパーで軽く水気をふく。','水気をふくと味がぼやけない'), (2,'重ねる','器にトマト、モッツァレラチーズ、バジルを交互に並べる。',null), (3,'仕上げ','塩、黒こしょうをふり、オリーブオイルを回しかける。',null)) as v(step_number, title, description, tips);

-- 76. キャロットラペ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'キャロットラペ','にんじんの甘みを酸味で引き立てるフランスの家庭の前菜',25,2,'western','master','きゃろっとらぺ','side','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'キャロットラペ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('くるみ','g',15::numeric,null), ('にんじん','本',1.5::numeric,null), ('オリーブオイル','大さじ',1.5::numeric,null), ('はちみつ','小さじ',1::numeric,null), ('レモン汁','大さじ',1::numeric,null), ('塩','小さじ',0.33::numeric,null), ('粒マスタード','小さじ',1::numeric,null), ('黒こしょう',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'切る','にんじんは細い千切りにする。','スライサーを使うと断面に味がよくなじむ'), (2,'塩もみする','塩をふって10分置き、水気をしぼる。',null), (3,'和える','オリーブオイル、レモン汁、はちみつ、粒マスタード、黒こしょうを混ぜてにんじんを和え、10分ほどなじませる。',null), (4,'仕上げ','砕いたくるみを散らす。はちみつを使うため1歳未満の乳児には与えない。',null)) as v(step_number, title, description, tips);

-- 77. さやいんげんのごま和え
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'さやいんげんのごま和え','香ばしいごまと甘みのある和え衣をからめた、お弁当にも合う副菜',10,2,'japanese','master','さやいんげんのごまあえ','side','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'さやいんげんのごま和え')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('さやいんげん','袋',1.5::numeric,null), ('しょうゆ','小さじ',2::numeric,null), ('すりごま','g',15::numeric,null), ('塩',null,null::numeric,'ゆで湯用'), ('砂糖','小さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'ゆでる','さやいんげんは両端を切り、塩を加えた湯で3分ほどゆでて冷水に取る。',null), (2,'切る','水気をふいて4cm長さに切る。','水気を残さないと味が薄まらない'), (3,'和える','すりごま、しょうゆ、砂糖を混ぜ、さやいんげんを加えて和える。',null)) as v(step_number, title, description, tips);

-- 78. たこときゅうりの酢の物
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'たこときゅうりの酢の物','歯ごたえを楽しむさっぱりした箸休め',15,2,'japanese','master','たこときゅうりのすのもの','side','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'たこときゅうりの酢の物')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('きゅうり','本',1::numeric,null), ('しょうが','かけ',0.5::numeric,null), ('たこ','g',100::numeric,'ゆでたもの'), ('わかめ','g',3::numeric,'乾燥'), ('しょうゆ','小さじ',1::numeric,null), ('塩','小さじ',0.25::numeric,null), ('砂糖','大さじ',1::numeric,null), ('酢','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','きゅうりは薄い輪切りにして塩をまぶし、5分置いて水気をしぼる。わかめは水で戻して水気を切り、たこは薄いそぎ切り、しょうがは千切りにする。',null), (2,'合わせ酢を作る','酢、砂糖、しょうゆを砂糖が溶けるまで混ぜる。',null), (3,'和える','きゅうり、わかめ、たこを合わせ酢で和え、しょうがをのせる。','食べる直前に和えると水っぽくならない')) as v(step_number, title, description, tips);

-- 79. たたききゅうり
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'たたききゅうり','たたいて味をなじませる中華風のすぐできる一品',10,2,'chinese','master','たたききゅうり','side','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'たたききゅうり')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('きゅうり','本',2::numeric,null), ('にんにく','かけ',0.5::numeric,null), ('ごま油','小さじ',2::numeric,null), ('しょうゆ','小さじ',2::numeric,null), ('塩','小さじ',0.25::numeric,null), ('白ごま','小さじ',1::numeric,null), ('砂糖','小さじ',0.5::numeric,null), ('酢','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'たたく','きゅうりは両端を落とし、めん棒でたたいてひびを入れ、一口大に割る。','割った断面に味がよくからむ'), (2,'塩もみする','塩をまぶして5分置き、出てきた水気をしぼる。',null), (3,'和える','すりおろしたにんにく、しょうゆ、酢、砂糖、ごま油を混ぜてきゅうりを和え、白ごまをふる。',null)) as v(step_number, title, description, tips);

-- 80. チョレギサラダ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'チョレギサラダ','ごま油と海苔の香りがきいた韓国風のグリーンサラダ',10,2,'korean','master','ちょれぎさらだ','side','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'チョレギサラダ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('きゅうり','本',0.5::numeric,null), ('サンチュ','袋',1::numeric,null), ('にんにく','かけ',0.25::numeric,null), ('レタス','玉',0.1::numeric,null), ('海苔','g',3::numeric,null), ('長ねぎ','本',0.25::numeric,null), ('ごま油','大さじ',1.5::numeric,null), ('しょうゆ','小さじ',2::numeric,null), ('塩',null,null::numeric,'適量'), ('白ごま','小さじ',1::numeric,null), ('酢','小さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'野菜を用意する','サンチュとレタスは食べやすくちぎり、冷水にさらして水気をしっかり切る。きゅうりは斜め薄切り、長ねぎは細切りにする。','水気を切るとドレッシングがよくからむ'), (2,'ドレッシングを作る','ごま油、しょうゆ、酢、すりおろしたにんにく、塩ひとつまみを混ぜる。',null), (3,'和える','食べる直前に野菜をドレッシングで和え、ちぎった海苔と白ごまを散らす。',null)) as v(step_number, title, description, tips);

-- 81. ニラチヂミ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ニラチヂミ','ニラたっぷりの生地をごま油でカリッと焼く韓国の粉もの',20,2,'korean','master','にらちぢみ','side','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'ニラチヂミ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('ニラ','束',1::numeric,null), ('にんじん','本',0.25::numeric,null), ('卵','個',1::numeric,null), ('ごま油','大さじ',2::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('ラー油',null,null::numeric,'適量'), ('小麦粉','g',70::numeric,null), ('片栗粉','g',30::numeric,null), ('白ごま','小さじ',1::numeric,null), ('酢','大さじ',1::numeric,null), ('鶏がらスープの素','小さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'生地を作る','小麦粉、片栗粉、鶏がらスープの素に、卵と水100mlを加えて混ぜる。4cm長さに切ったニラと細切りのにんじんを加える。','片栗粉を入れるとカリッと焼ける'), (2,'焼く','フライパンにごま油の半量を熱して生地を薄く広げ、中火で3〜4分焼く。',null), (3,'返す','返して鍋肌から残りのごま油を回し入れ、押さえながらさらに3〜4分、カリッとするまで焼く。',null), (4,'仕上げ','食べやすく切り、しょうゆ、酢、ラー油、白ごまを混ぜたたれを添える。',null)) as v(step_number, title, description, tips);

-- 82. フライドポテト
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'フライドポテト','外はカリッと中はほくほくに二度揚げする定番おつまみ',30,2,'western','master','ふらいどぽてと','side','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'フライドポテト')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('じゃがいも','個',3::numeric,null), ('ケチャップ',null,null::numeric,'適量'), ('サラダ油',null,null::numeric,'揚げ油'), ('塩','小さじ',0.33::numeric,null), ('片栗粉','大さじ',1.5::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','じゃがいもは芽と緑色の部分を取り除いて1cm角の棒状に切り、水に10分さらして水気をしっかりふく。片栗粉をまぶす。',null), (2,'一度目を揚げる','160℃に熱したサラダ油で5〜6分、竹串が通るまで揚げて取り出す。',null), (3,'二度目を揚げる','油を190℃に上げ、1〜2分、きつね色になるまで揚げる。','二度揚げで水分が飛びカリッとする'), (4,'仕上げ','油を切り、熱いうちに塩をふってケチャップを添える。',null)) as v(step_number, title, description, tips);

-- 83. 揚げ出し豆腐
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '揚げ出し豆腐','カリッと揚げた豆腐に熱いだしをかけた居酒屋の定番',35,2,'japanese','master','あげだしどうふ','side','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '揚げ出し豆腐')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('しょうが','かけ',0.5::numeric,null), ('大根','本',0.1::numeric,null), ('小ねぎ','束',0.1::numeric,null), ('木綿豆腐','丁',1::numeric,null), ('サラダ油',null,null::numeric,'揚げ油'), ('しょうゆ','大さじ',1.5::numeric,null), ('だしの素','小さじ',0.5::numeric,null), ('みりん','大さじ',1.5::numeric,null), ('片栗粉','大さじ',4::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'水切りする','木綿豆腐はペーパーで包み、重しをして20分ほど水切りし、6等分に切る。','水気が残ると油がはねるのでしっかりふく'), (2,'つゆを作る','小鍋に水150ml、だしの素、しょうゆ、みりんを入れてひと煮立ちさせる。',null), (3,'揚げる','豆腐に片栗粉をまぶし、170〜180℃に熱したサラダ油で4〜5分、表面がカリッとするまで揚げる。',null), (4,'仕上げ','器に盛って熱いつゆをかけ、大根おろし、おろししょうが、小口切りの小ねぎをのせる。',null)) as v(step_number, title, description, tips);

-- 84. 焼きなす
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '焼きなす','直火で焼いた香ばしさととろける食感のなす料理',20,2,'japanese','master','やきなす','side','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '焼きなす')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('かつお節',null,null::numeric,'適量'), ('しょうが','かけ',1::numeric,null), ('なす','本',4::numeric,null), ('しょうゆ','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','なすはがくのひらひらした部分を切り落とし、皮に縦の切り込みを数本入れる。','切り込みがあると破裂を防ぎ、皮もむきやすい'), (2,'焼く','魚焼きグリルの強火で、返しながら10〜12分、皮が黒く焦げて中がやわらかくなるまで焼く。',null), (3,'皮をむく','粗熱が取れたら竹串を使って皮をむき、食べやすく切る。',null), (4,'仕上げ','器に盛り、おろししょうがとかつお節をのせてしょうゆをかける。',null)) as v(step_number, title, description, tips);

-- 85. 牛肉とごぼうのしぐれ煮
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '牛肉とごぼうのしぐれ煮','しょうがをきかせて甘辛く煮詰めた作り置き向きのおかず',25,2,'japanese','master','ぎゅうにくとごぼうのしぐれに','side','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '牛肉とごぼうのしぐれ煮')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('ごぼう','本',1::numeric,null), ('しょうが','かけ',2::numeric,null), ('牛切り落とし','g',200::numeric,null), ('サラダ油','小さじ',1::numeric,null), ('しょうゆ','大さじ',3::numeric,null), ('みりん','大さじ',2::numeric,null), ('砂糖','大さじ',1.5::numeric,null), ('酒','大さじ',3::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','ごぼうはささがきにして水に5分さらし、水気を切る。しょうがは千切り、牛肉は食べやすく切る。',null), (2,'炒める','鍋にサラダ油を熱してごぼうを炒め、しんなりしたら牛肉としょうがを加えて色が変わるまで炒める。',null), (3,'煮る','酒、みりん、砂糖、しょうゆを加え、混ぜながら中火で煮る。',null), (4,'仕上げ','汁気がほとんどなくなるまで煮詰める。','汁気をしっかり飛ばすと日持ちがよくなる')) as v(step_number, title, description, tips);

-- 86. 生春巻き
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '生春巻き','えびと野菜を透けるライスペーパーで巻くベトナム料理',25,2,'ethnic','master','なまはるまき','side','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = '生春巻き')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('えび','g',100::numeric,'8尾ほど'), ('きゅうり','本',0.5::numeric,null), ('にんじん','本',0.25::numeric,null), ('ライスペーパー','枚',4::numeric,null), ('レタス','玉',0.1::numeric,null), ('春雨','g',20::numeric,null), ('青じそ','枚',4::numeric,null), ('スイートチリソース','大さじ',3::numeric,null), ('塩',null,null::numeric,'ゆで湯用')) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'具を用意する','えびは背わたを取って塩を加えた湯で中まで火が通るまでゆで、殻をむいて厚みを半分に切る。春雨は表示どおりに戻して水気を切る。レタスはちぎり、きゅうりとにんじんは細切りにする。',null), (2,'皮を戻す','ライスペーパーを水にさっとくぐらせ、ぬれぶきんの上に広げる。','少し固いうちに巻き始めるとちょうどよくやわらかくなる'), (3,'巻く','手前にレタス、春雨、きゅうり、にんじんをのせてひと巻きし、青じそとえびを並べて両端を折り、きつめに巻く。',null), (4,'仕上げ','食べやすく切り、スイートチリソースを添える。',null)) as v(step_number, title, description, tips);

-- 87. 紅白なます
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '紅白なます','大根とにんじんの甘酢漬けでお正月に欠かせない一品',40,2,'japanese','master','こうはくなます','side','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '紅白なます')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('にんじん','本',0.33::numeric,null), ('ゆず','個',0.25::numeric,null), ('大根','本',0.25::numeric,null), ('塩','小さじ',0.5::numeric,null), ('砂糖','大さじ',1.5::numeric,null), ('酢','大さじ',3::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'切る','大根とにんじんは同じ長さの細い千切りにする。','にんじんをやや細く切ると色のつり合いがよい'), (2,'塩もみする','塩をふってもみ、10分置いて水気をしっかりしぼる。',null), (3,'漬ける','酢と砂糖を混ぜて溶かし、大根とにんじん、千切りにしたゆずの皮を加えて和え、冷蔵庫で20分以上なじませる。',null)) as v(step_number, title, description, tips);

-- 88. 菜の花のからし和え
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '菜の花のからし和え','ほろ苦い菜の花にからしをきかせた春の小鉢',10,2,'japanese','master','なのはなのからしあえ','side','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '菜の花のからし和え')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('かつお節',null,null::numeric,'適量'), ('菜の花','束',1::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('だしの素','小さじ',0.25::numeric,null), ('ねりからし','小さじ',0.5::numeric,null), ('みりん','小さじ',1::numeric,null), ('塩',null,null::numeric,'ゆで湯用')) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'ゆでる','菜の花は根元を切り落とし、塩を加えた湯で茎から入れて1分ほどゆで、冷水に取る。','ゆですぎると食感と色が損なわれる'), (2,'切る','水気をしっかりしぼり、4cm長さに切る。',null), (3,'和え衣を作る','みりんは電子レンジで沸騰させてアルコールを飛ばし、しょうゆ、湯大さじ1で溶いただしの素、ねりからしと混ぜる。',null), (4,'和える','菜の花を和え衣で和え、かつお節をのせる。',null)) as v(step_number, title, description, tips);

-- 89. 里芋の煮っころがし
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '里芋の煮っころがし','ねっとりした里芋に甘辛い煮汁をからめた家庭の煮物',35,2,'japanese','master','さといものにっころがし','side','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '里芋の煮っころがし')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('さといも','個',8::numeric,null), ('しょうゆ','大さじ',2::numeric,null), ('だしの素','小さじ',0.5::numeric,null), ('みりん','大さじ',2::numeric,null), ('砂糖','大さじ',1.5::numeric,null), ('酒','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','さといもは皮をむいて水で洗い、水から5分ほど下ゆでしてぬめりを洗い流す。','皮をむく前に洗って乾かすとすべりにくい'), (2,'煮る','鍋に水250ml、だしの素、酒、砂糖、みりん、さといもを入れ、落としぶたをして弱めの中火で10分煮る。',null), (3,'味をつける','しょうゆを加え、竹串がすっと通るまでさらに10分ほど煮る。',null), (4,'仕上げ','落としぶたを取って火を強め、鍋をゆすりながら煮汁をからめる。',null)) as v(step_number, title, description, tips);

-- 90. 高野豆腐の煮物
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '高野豆腐の煮物','だしをたっぷり含んだやさしい味の作り置きおかず',25,2,'japanese','master','こうやどうふのにもの','side','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '高野豆腐の煮物')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('にんじん','本',0.33::numeric,null), ('干ししいたけ','g',9::numeric,null), ('絹さや','袋',0.25::numeric,null), ('高野豆腐','個',3::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('だしの素','小さじ',1::numeric,null), ('みりん','大さじ',1::numeric,null), ('塩',null,null::numeric,'適量'), ('砂糖','大さじ',1.5::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'戻す','高野豆腐は袋の表示どおりに戻し、水気をしぼって4つに切る。干ししいたけは水200mlで戻して半分に切り、戻し汁は取っておく。にんじんは5mm厚さの輪切りにする。',null), (2,'煮る','鍋に戻し汁と水を合わせて400ml、だしの素、砂糖、みりんを煮立て、高野豆腐、しいたけ、にんじんを入れて落としぶたをし、弱火で8分煮る。',null), (3,'味をつける','しょうゆと塩ひとつまみを加えて、さらに7分ほど煮る。',null), (4,'仕上げ','絹さやを加えて1〜2分煮、火を止めて味を含ませる。','冷める間に味が染み込む')) as v(step_number, title, description, tips);

-- 91. 鯛のカルパッチョ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鯛のカルパッチョ','薄切りの鯛をレモンとオリーブオイルで味わう前菜',15,2,'italian','master','たいのかるぱっちょ','side','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '鯛のカルパッチョ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('ベビーリーフ','袋',0.5::numeric,null), ('ミニトマト','パック',0.25::numeric,null), ('鯛','切れ',2::numeric,'刺身用'), ('オリーブオイル','大さじ',1.5::numeric,null), ('レモン汁','小さじ',2::numeric,null), ('塩','小さじ',0.25::numeric,null), ('黒こしょう',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'切る','刺身用の鯛は薄いそぎ切りにし、ミニトマトは4つに切る。','鯛と器をよく冷やしておくとおいしい'), (2,'盛り付ける','冷やした器に鯛を重ならないように並べ、ベビーリーフとミニトマトを散らす。',null), (3,'仕上げ','塩と黒こしょうをふり、オリーブオイルとレモン汁を混ぜて食べる直前にかける。',null)) as v(step_number, title, description, tips);

-- 92. いわしのつみれ汁
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'いわしのつみれ汁','ふんわりしたいわしの団子から濃いだしが出る汁物',30,2,'japanese','master','いわしのつみれじる','soup','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = 'いわしのつみれ汁')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('いわし','尾',3::numeric,null), ('しょうが','かけ',1::numeric,null), ('にんじん','本',0.25::numeric,null), ('大根','本',0.1::numeric,null), ('長ねぎ','本',0.5::numeric,null), ('しょうゆ','小さじ',1::numeric,null), ('だしの素','小さじ',0.5::numeric,null), ('味噌','大さじ',2::numeric,null), ('片栗粉','大さじ',1::numeric,null), ('酒','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','いわしは頭と内臓を取って手開きにし、中骨と皮を取る。大根とにんじんはいちょう切り、長ねぎの半分はみじん切り、残りは小口切りにする。',null), (2,'つみれを作る','いわしを包丁で細かくたたき、みじん切りの長ねぎ、すりおろしたしょうが、味噌小さじ1、片栗粉を加えて粘りが出るまで混ぜる。','味噌を入れると臭みが消える'), (3,'煮る','鍋に水600ml、だしの素、酒、大根、にんじんを入れてやわらかくなるまで煮る。つみれをスプーンで丸めて落とし、浮いてから3分ほど煮て中まで火を通す。',null), (4,'仕上げ','火を弱めて残りの味噌を溶き入れ、しょうゆを加えて小口切りの長ねぎを散らす。',null)) as v(step_number, title, description, tips);

-- 93. オニオングラタンスープ
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'オニオングラタンスープ','あめ色玉ねぎの甘みとチーズを味わう熱々のスープ',60,2,'western','master','おにおんぐらたんすーぷ','soup','normal'
  where not exists (select 1 from public.recipes where scope='master' and name = 'オニオングラタンスープ')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('にんにく','かけ',0.5::numeric,null), ('バゲット','本',0.2::numeric,null), ('ピザ用チーズ','g',60::numeric,null), ('玉ねぎ','個',2::numeric,null), ('コンソメ','小さじ',2::numeric,null), ('バター','g',20::numeric,null), ('塩','小さじ',0.25::numeric,null), ('白ワイン','ml',50::numeric,null), ('黒こしょう',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'玉ねぎを炒める','玉ねぎは薄切りにし、鍋に溶かしたバターで塩を加えて炒める。中火から弱火で30分ほど、焦げそうなら水を少し足しながらあめ色にする。','鍋底の焦げ色を水でこそげると早く色づく'), (2,'煮る','白ワインを加えて煮立て、水500mlとコンソメを加えて10分煮る。',null), (3,'パンを焼く','バゲットは2cm厚さに切り、オーブントースターで焼いてにんにくの切り口をこすりつける。',null), (4,'仕上げ','耐熱の器にスープを注いでバゲットとピザ用チーズをのせ、220℃のオーブンかトースターで焼き色がつくまで焼き、黒こしょうをふる。',null)) as v(step_number, title, description, tips);

-- 94. お雑煮
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'お雑煮','焼いた角もちをすまし仕立てで味わう関東風のお正月料理',25,2,'japanese','master','おぞうに','soup','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'お雑煮')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('かまぼこ','本',0.25::numeric,null), ('しいたけ','個',2::numeric,null), ('にんじん','本',0.25::numeric,null), ('みつば',null,null::numeric,'適量'), ('もち','個',4::numeric,null), ('小松菜','束',0.25::numeric,null), ('鶏もも肉','g',100::numeric,null), ('しょうゆ','大さじ',1::numeric,null), ('だしの素','小さじ',1::numeric,null), ('みりん','大さじ',1::numeric,null), ('塩','小さじ',0.25::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','鶏もも肉は小さめの一口大、にんじんは薄い輪切り、かまぼこは薄切りにし、しいたけは軸を取る。小松菜はゆでて4cm長さに切る。',null), (2,'つゆを作る','鍋に水600mlとだしの素、にんじん、鶏肉、しいたけを入れて煮立て、あくを取りながら中まで火が通るまで煮る。しょうゆ、みりん、塩で味をつける。',null), (3,'もちを焼く','もちをオーブントースターでふくらんで焼き色がつくまで焼く。','焼いてから入れると香ばしく煮くずれしにくい'), (4,'仕上げ','器にもちを入れて具とつゆを注ぎ、小松菜、かまぼこ、みつばをのせる。もちは小さく切り、よくかんで食べる。',null)) as v(step_number, title, description, tips);

-- 95. クラムチャウダー
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'クラムチャウダー','あさりと野菜のうま味が溶けたミルク仕立てのスープ',30,2,'western','master','くらむちゃうだー','soup','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'クラムチャウダー')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('あさり','g',250::numeric,'砂抜き済み'), ('じゃがいも','個',1::numeric,null), ('にんじん','本',0.33::numeric,null), ('パセリ',null,null::numeric,'適量'), ('ベーコン','枚',3::numeric,null), ('牛乳','ml',300::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('こしょう',null,null::numeric,'適量'), ('コンソメ','小さじ',1::numeric,null), ('バター','g',20::numeric,null), ('塩',null,null::numeric,'適量'), ('小麦粉','大さじ',2::numeric,null), ('白ワイン','ml',50::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'あさりを蒸す','鍋に洗ったあさりと白ワインを入れてふたをし、口が開くまで蒸す。身を殻から外し、蒸し汁は取っておく。口が開かないものは取り除く。',null), (2,'炒める','ベーコン、じゃがいも、玉ねぎ、にんじんを1cm角に切り、鍋に溶かしたバターで炒める。小麦粉をふり入れて粉気がなくなるまで炒める。','弱火で炒めると小麦粉が焦げない'), (3,'煮る','蒸し汁と水200ml、コンソメを加えて混ぜ、野菜がやわらかくなるまで10分ほど煮る。',null), (4,'仕上げ','牛乳とあさりの身を加えて煮立てないように温め、塩とこしょうで味をととのえ、刻んだパセリをふる。',null)) as v(step_number, title, description, tips);

-- 96. しじみの味噌汁
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'しじみの味噌汁','しじみのうま味だけで十分おいしい朝の味噌汁',15,2,'japanese','master','しじみのみそしる','soup','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'しじみの味噌汁')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('しじみ','パック',1::numeric,'砂抜き済み'), ('小ねぎ','束',0.1::numeric,null), ('昆布','g',3::numeric,null), ('味噌','大さじ',1.5::numeric,null), ('酒','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'しじみを洗う','砂抜きしたしじみは殻をこすり合わせて洗う。',null), (2,'煮る','鍋に水400ml、昆布、酒、しじみを入れて弱めの中火にかけ、沸く直前に昆布を取り出す。あくを取り、口が開くまで煮る。','水から煮るとうま味がよく出る'), (3,'仕上げ','火を弱めて味噌を溶き入れ、沸騰させないように温めて器に注ぎ、小口切りの小ねぎを散らす。口が開かない貝は取り除く。',null)) as v(step_number, title, description, tips);

-- 97. はまぐりのお吸い物
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'はまぐりのお吸い物','ひな祭りやお祝いの席に合う上品な潮汁',15,2,'japanese','master','はまぐりのおすいもの','soup','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'はまぐりのお吸い物')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('はまぐり','個',6::numeric,'砂抜き済み'), ('みつば',null,null::numeric,'適量'), ('昆布','g',5::numeric,null), ('しょうゆ','小さじ',0.5::numeric,null), ('塩',null,null::numeric,'適量'), ('酒','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'はまぐりを洗う','砂抜きしたはまぐりは殻をこすり合わせて洗う。',null), (2,'煮る','鍋に水400ml、昆布、酒、はまぐりを入れて弱めの中火にかけ、沸く直前に昆布を取り出す。あくを取り、口が開くまで煮る。',null), (3,'味をととのえる','口が開かない貝を取り除き、味をみてからしょうゆと塩を加える。','貝から塩気が出るので塩は最後に少しずつ入れる'), (4,'仕上げ','器に盛り、刻んだみつばを添える。',null)) as v(step_number, title, description, tips);

-- 98. 酸辣湯
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '酸辣湯','酢の酸味とラー油の辛みが食欲をそそる中華スープ',20,2,'chinese','master','さんらーたん','soup','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = '酸辣湯')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('しいたけ','個',2::numeric,null), ('たけのこ','個',0.25::numeric,'ゆでたもの'), ('卵','個',1::numeric,null), ('絹豆腐','丁',0.5::numeric,null), ('豚こま切れ肉','g',80::numeric,null), ('長ねぎ','本',0.25::numeric,null), ('こしょう',null,null::numeric,'適量'), ('しょうゆ','大さじ',1::numeric,null), ('ラー油','小さじ',1::numeric,null), ('片栗粉','大さじ',1.5::numeric,null), ('酢','大さじ',2::numeric,null), ('鶏がらスープの素','大さじ',1::numeric,null)) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'下ごしらえ','豚肉、しいたけ、たけのこ、絹豆腐は細切りにし、長ねぎは小口切りにする。',null), (2,'煮る','鍋に水600mlと鶏がらスープの素を煮立て、豚肉、しいたけ、たけのこを加えてあくを取りながら火が通るまで煮、豆腐としょうゆを加える。',null), (3,'とろみをつける','同量の水で溶いた片栗粉を加えてとろみをつけ、溶いた卵を細く回し入れる。','とろみをつけてから卵を入れるとふんわり固まる'), (4,'仕上げ','火を止めて酢とこしょうを加え、器に盛ってラー油をたらし、長ねぎを散らす。',null)) as v(step_number, title, description, tips);

-- 99. たまごサンド
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'たまごサンド','ゆで卵とマヨネーズをたっぷりはさんだ定番サンドイッチ',25,2,'western','master','たまごさんど','breakfast','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'たまごサンド')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('卵','個',3::numeric,null), ('牛乳','ml',15::numeric,null), ('食パン','枚',4::numeric,null), ('こしょう',null,null::numeric,'適量'), ('バター','g',10::numeric,null), ('マヨネーズ','大さじ',3::numeric,null), ('塩',null,null::numeric,'適量'), ('砂糖',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'卵をゆでる','卵は沸騰した湯で11分ゆで、冷水に取って殻をむく。',null), (2,'フィリングを作る','卵の黄身をつぶしてマヨネーズ、牛乳、塩、こしょう、砂糖ひとつまみを混ぜ、粗く刻んだ白身を加えて和える。','黄身と白身を分けると食感が残る'), (3,'はさむ','食パンにやわらかくしたバターを塗り、フィリングをはさむ。',null), (4,'仕上げ','ラップで包んで5分ほどなじませ、食べやすく切る。',null)) as v(step_number, title, description, tips);

-- 100. スイートポテト
with r as (
  insert into public.recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'スイートポテト','さつまいもの自然な甘みを生かしたなめらかな焼き菓子',45,2,'western','master','すいーとぽてと','dessert','easy'
  where not exists (select 1 from public.recipes where scope='master' and name = 'スイートポテト')
  returning id
), ing as (
  insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note from r
  cross join (values ('さつまいも','本',1::numeric,null), ('卵','個',1::numeric,'卵黄のみ使用'), ('生クリーム','ml',30::numeric,null), ('バター','g',20::numeric,null), ('バニラエッセンス',null,null::numeric,'適量'), ('砂糖','大さじ',2.5::numeric,null), ('黒ごま',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join public.ingredients i on i.scope='master' and i.status='active' and i.normalized_name = lower(v.name)
  returning 1
)
insert into public.recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips from r
cross join (values (1,'やわらかくする','さつまいもは皮をむいて2cm厚さに切り、水にさらしてから竹串がすっと通るまでゆで、湯を切る。',null), (2,'生地を作る','熱いうちになめらかにつぶし、バター、砂糖、生クリーム、卵黄の半量、バニラエッセンスを加えて混ぜる。','熱いうちにつぶすとなめらかになる'), (3,'成形する','6等分して舟形に整え、天板に並べて残りの卵黄を塗り、黒ごまをふる。',null), (4,'焼く','200℃に予熱したオーブンで12〜15分、表面に焼き色がつくまで焼く。',null)) as v(step_number, title, description, tips);

commit;
