-- mealink レシピ100件投入SQL（冪等: 同名レシピはスキップ）
-- 生成元: recipes_100.md / servings=1、調味料は手順descriptionに含めず主材料のみ recipe_ingredients に投入
begin;

-- 追加する食材マスタ（既存に無い主材料）
insert into ingredients (name, name_kana, normalized_name, scope, status) select '梅干し', '梅干し', '梅干し', 'master', 'active' where not exists (select 1 from ingredients where name = '梅干し');
insert into ingredients (name, name_kana, normalized_name, scope, status) select '焼きそば麺', '焼きそば麺', '焼きそば麺', 'master', 'active' where not exists (select 1 from ingredients where name = '焼きそば麺');
insert into ingredients (name, name_kana, normalized_name, scope, status) select '鮭フレーク', '鮭フレーク', '鮭フレーク', 'master', 'active' where not exists (select 1 from ingredients where name = '鮭フレーク');
insert into ingredients (name, name_kana, normalized_name, scope, status) select 'きくらげ', 'きくらげ', 'きくらげ', 'master', 'active' where not exists (select 1 from ingredients where name = 'きくらげ');
insert into ingredients (name, name_kana, normalized_name, scope, status) select 'うずら卵', 'うずら卵', 'うずら卵', 'master', 'active' where not exists (select 1 from ingredients where name = 'うずら卵');
insert into ingredients (name, name_kana, normalized_name, scope, status) select 'キムチ', 'キムチ', 'キムチ', 'master', 'active' where not exists (select 1 from ingredients where name = 'キムチ');
insert into ingredients (name, name_kana, normalized_name, scope, status) select 'ココナッツミルク', 'ココナッツミルク', 'ココナッツミルク', 'master', 'active' where not exists (select 1 from ingredients where name = 'ココナッツミルク');
insert into ingredients (name, name_kana, normalized_name, scope, status) select 'ホットケーキミックス', 'ホットケーキミックス', 'ホットケーキミックス', 'master', 'active' where not exists (select 1 from ingredients where name = 'ホットケーキミックス');
insert into ingredients (name, name_kana, normalized_name, scope, status) select '青のり', '青のり', '青のり', 'master', 'active' where not exists (select 1 from ingredients where name = '青のり');
insert into ingredients (name, name_kana, normalized_name, scope, status) select 'ピーナッツ', 'ピーナッツ', 'ピーナッツ', 'master', 'active' where not exists (select 1 from ingredients where name = 'ピーナッツ');
insert into ingredients (name, name_kana, normalized_name, scope, status) select '山椒', '山椒', '山椒', 'master', 'active' where not exists (select 1 from ingredients where name = '山椒');

-- 1. 鶏むね肉の梅しそ焼き
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鶏むね肉の梅しそ焼き', '鶏むね肉は焼きすぎないと、しっとり仕上がる。', 15, 1, 'japanese', 'master', 'とりむねにくのうめしそやき', 'main', 'easy'
  where not exists (select 1 from recipes where name = '鶏むね肉の梅しそ焼き')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('鶏むね肉','g',150::numeric,null), ('青じそ','枚',4::numeric,null), ('梅干し','個',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'鶏むね肉をそぎ切りにして酒を','鶏むね肉をそぎ切りにして酒をもみ込む。（調味料: 酒大さじ1、片栗粉大さじ1、サラダ油小さじ2、しょうゆ小さじ1）',null), (2,'たたいた梅干しと大葉をのせ','たたいた梅干しと大葉をのせ、片栗粉をまぶす。',null), (3,'フライパンで両面を焼く','フライパンで両面を焼く。',null), (4,'しょうゆを回しかけて仕上げる','しょうゆを回しかけて仕上げる。','鶏むね肉は焼きすぎないと、しっとり仕上がる。')) as v(step_number, title, description, tips);

-- 2. 豚こま肉と白菜のうま煮
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '豚こま肉と白菜のうま煮', '白菜の芯は先に入れると火の通りがそろう。', 20, 1, 'japanese', 'master', 'ぶたこまにくとはくさいのうまに', 'main', 'easy'
  where not exists (select 1 from recipes where name = '豚こま肉と白菜のうま煮')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('豚こま切れ肉','g',100::numeric,null), ('白菜','g',200::numeric,null), ('にんじん','本',0.25::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'白菜とにんじんを食べやすく切','白菜とにんじんを食べやすく切る。（調味料: だし汁150ml、しょうゆ大さじ1、みりん大さじ1、砂糖小さじ1、ごま油小さじ1）',null), (2,'鍋で豚こま肉を炒める','鍋で豚こま肉を炒める。',null), (3,'野菜とだし汁','野菜とだし汁、調味料を加える。',null), (4,'蓋をして10分煮る','蓋をして10分煮る。','白菜の芯は先に入れると火の通りがそろう。')) as v(step_number, title, description, tips);

-- 3. 鮭ときのこのホイル焼き
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鮭ときのこのホイル焼き', 'フライパンに水を少し入れると焦げにくい。', 20, 1, 'japanese', 'master', 'さけときのこのほいるやき', 'main', 'easy'
  where not exists (select 1 from recipes where name = '鮭ときのこのホイル焼き')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('鮭','切れ',1::numeric,null), ('しめじ','g',50::numeric,null), ('玉ねぎ','個',0.25::numeric,null), ('長ねぎ','cm',5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'アルミホイルに玉ねぎを敷き','アルミホイルに玉ねぎを敷き、鮭ときのこをのせる。（調味料: バター10g、酒大さじ1、しょうゆ小さじ2、塩こしょう少々）',null), (2,'バターと酒','バターと酒、塩こしょうを加えて包む。',null), (3,'フライパンで蓋をして12分蒸','フライパンで蓋をして12分蒸し焼きにする。',null), (4,'しょうゆをかけて食べる','しょうゆをかけて食べる。','フライパンに水を少し入れると焦げにくい。')) as v(step_number, title, description, tips);

-- 4. さんまの塩焼き
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'さんまの塩焼き', '皮目から焼くと身が崩れにくい。', 20, 1, 'japanese', 'master', 'さんまのしおやき', 'main', 'easy'
  where not exists (select 1 from recipes where name = 'さんまの塩焼き')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('さんま','尾',1::numeric,null), ('大根',null,null::numeric,'適量'), ('レモン','個',0.25::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'さんまに塩を振って10分置く','さんまに塩を振って10分置く。（調味料: 塩小さじ1/2、しょうゆ適量）',null), (2,'水分を拭き取る','水分を拭き取る。',null), (3,'グリルまたはフライパンで両面','グリルまたはフライパンで両面を焼く。',null), (4,'大根おろしと柑橘を添える','大根おろしと柑橘を添える。','皮目から焼くと身が崩れにくい。')) as v(step_number, title, description, tips);

-- 5. 鶏もも肉のみぞれ煮
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鶏もも肉のみぞれ煮', '大根おろしは煮すぎないほうが風味が残る。', 25, 1, 'japanese', 'master', 'とりももにくのみぞれに', 'main', 'easy'
  where not exists (select 1 from recipes where name = '鶏もも肉のみぞれ煮')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('鶏もも肉','g',150::numeric,null), ('大根','g',150::numeric,null), ('長ねぎ','cm',5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'鶏もも肉に片栗粉をまぶして焼','鶏もも肉に片栗粉をまぶして焼く。（調味料: しょうゆ大さじ1.5、みりん大さじ1、砂糖小さじ1、水100ml、片栗粉大さじ1）',null), (2,'水と調味料を加える','水と調味料を加える。',null), (3,'大根おろしを汁ごと加えて8分','大根おろしを汁ごと加えて8分煮る。',null), (4,'小口切りの長ねぎをのせる','小口切りの長ねぎをのせる。','大根おろしは煮すぎないほうが風味が残る。')) as v(step_number, title, description, tips);

-- 6. 豚こま肉の味噌炒め
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '豚こま肉の味噌炒め', '味噌だれは最後に入れると焦げにくい。', 15, 1, 'japanese', 'master', 'ぶたこまにくのみそいため', 'main', 'easy'
  where not exists (select 1 from recipes where name = '豚こま肉の味噌炒め')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('豚こま切れ肉','g',120::numeric,null), ('キャベツ','g',150::numeric,null), ('玉ねぎ','個',0.25::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'調味料を混ぜておく','調味料を混ぜておく。（調味料: 味噌大さじ1、みりん大さじ1、砂糖小さじ1、しょうゆ小さじ1、サラダ油小さじ2）',null), (2,'豚こま肉を炒める','豚こま肉を炒める。',null), (3,'キャベツと玉ねぎを加えて炒め','キャベツと玉ねぎを加えて炒める。',null), (4,'合わせ味噌を絡める','合わせ味噌を絡める。','味噌だれは最後に入れると焦げにくい。')) as v(step_number, title, description, tips);

-- 7. 豆腐ステーキのきのこあん
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '豆腐ステーキのきのこあん', '豆腐はキッチンペーパーで包むと焼き色がつきやすい。', 20, 1, 'japanese', 'master', 'とうふすてーきのきのこあん', 'main', 'easy'
  where not exists (select 1 from recipes where name = '豆腐ステーキのきのこあん')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('木綿豆腐','丁',0.5::numeric,null), ('しめじ','g',50::numeric,null), ('えのき','g',50::numeric,null), ('長ねぎ','cm',5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'豆腐の水気を切り','豆腐の水気を切り、両面を焼く。（調味料: だし汁150ml、しょうゆ大さじ1、みりん大さじ1、片栗粉小さじ2、サラダ油小さじ2）',null), (2,'きのこを炒める','きのこを炒める。',null), (3,'だし汁と調味料で煮て','だし汁と調味料で煮て、水溶き片栗粉でとろみをつける。',null), (4,'豆腐にあんをかける','豆腐にあんをかける。','豆腐はキッチンペーパーで包むと焼き色がつきやすい。')) as v(step_number, title, description, tips);

-- 8. なすの豚肉巻き
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'なすの豚肉巻き', '巻き終わりを下にして焼くとほどけにくい。', 20, 1, 'japanese', 'master', 'なすのぶたにくまき', 'main', 'easy'
  where not exists (select 1 from recipes where name = 'なすの豚肉巻き')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('なす','本',1::numeric,null), ('豚バラ肉','g',80::numeric,null), ('青じそ','枚',4::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'なすを縦4等分に切る','なすを縦4等分に切る。（調味料: しょうゆ大さじ1、みりん大さじ1、砂糖小さじ1、片栗粉小さじ1）',null), (2,'大葉と豚肉を巻き','大葉と豚肉を巻き、片栗粉をまぶす。',null), (3,'フライパンで転がしながら焼く','フライパンで転がしながら焼く。',null), (4,'調味料を絡めて照りを出す','調味料を絡めて照りを出す。','巻き終わりを下にして焼くとほどけにくい。')) as v(step_number, title, description, tips);

-- 9. 鶏むね肉のレモン醤油焼き
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鶏むね肉のレモン醤油焼き', 'レモンは火を止めてから絞ると香りが立つ。', 15, 1, 'japanese', 'master', 'とりむねにくのれもんしょうゆやき', 'main', 'easy'
  where not exists (select 1 from recipes where name = '鶏むね肉のレモン醤油焼き')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('鶏むね肉','g',150::numeric,null), ('レモン','個',0.25::numeric,null), ('キャベツ','g',100::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'鶏むね肉をそぎ切りにして片栗','鶏むね肉をそぎ切りにして片栗粉をまぶす。（調味料: しょうゆ大さじ1、みりん大さじ1、にんにくチューブ1cm、片栗粉大さじ1、サラダ油小さじ2）',null), (2,'フライパンで両面を焼く','フライパンで両面を焼く。',null), (3,'しょうゆ','しょうゆ、みりん、にんにくを絡める。',null), (4,'レモン汁を絞り','レモン汁を絞り、千切りキャベツを添える。','レモンは火を止めてから絞ると香りが立つ。')) as v(step_number, title, description, tips);

-- 10. あじの南蛮漬け
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'あじの南蛮漬け', '作り置きでき、翌日は味がよく染みる。', 25, 1, 'japanese', 'master', 'あじのなんばんづけ', 'main', 'easy'
  where not exists (select 1 from recipes where name = 'あじの南蛮漬け')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('あじ','尾',2::numeric,'切り身'), ('玉ねぎ','個',0.25::numeric,null), ('にんじん','本',0.25::numeric,null), ('ピーマン','個',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'野菜を細切りにして南蛮酢に漬','野菜を細切りにして南蛮酢に漬ける。（調味料: 酢大さじ3、しょうゆ大さじ2、砂糖大さじ1.5、水大さじ2、片栗粉大さじ2、サラダ油適量）',null), (2,'あじに片栗粉をまぶして揚げ焼','あじに片栗粉をまぶして揚げ焼きする。',null), (3,'熱いうちに南蛮酢へ入れる','熱いうちに南蛮酢へ入れる。',null), (4,'10分以上置いて味をなじませ','10分以上置いて味をなじませる。','作り置きでき、翌日は味がよく染みる。')) as v(step_number, title, description, tips);

-- 11. 厚揚げと小松菜の煮浸し
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '厚揚げと小松菜の煮浸し', '小松菜は最後に入れると色よく仕上がる。', 15, 1, 'japanese', 'master', 'あつあげとこまつなのにびたし', 'main', 'easy'
  where not exists (select 1 from recipes where name = '厚揚げと小松菜の煮浸し')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('厚揚げ','枚',1::numeric,null), ('小松菜','株',2::numeric,null), ('しめじ','g',50::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'厚揚げを食べやすく切る','厚揚げを食べやすく切る。（調味料: だし汁150ml、しょうゆ大さじ1、みりん大さじ1、砂糖小さじ1）',null), (2,'鍋にだし汁と調味料','鍋にだし汁と調味料、厚揚げ、しめじを入れて煮る。',null), (3,'小松菜を加えて2分煮る','小松菜を加えて2分煮る。',null), (4,'器に盛る','器に盛る。','小松菜は最後に入れると色よく仕上がる。')) as v(step_number, title, description, tips);

-- 12. 豚こま肉とキャベツの蒸し煮
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '豚こま肉とキャベツの蒸し煮', '野菜の水分で蒸すので水は不要。', 15, 1, 'japanese', 'master', 'ぶたこまにくときゃべつのむしに', 'main', 'easy'
  where not exists (select 1 from recipes where name = '豚こま肉とキャベツの蒸し煮')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('豚こま切れ肉','g',100::numeric,null), ('キャベツ','g',200::numeric,null), ('もやし','g',100::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'フライパンにキャベツ','フライパンにキャベツ、もやし、豚こま肉を重ねる。（調味料: 酒大さじ2、ポン酢しょうゆ大さじ2、ごま油小さじ1、白ごま適量）',null), (2,'酒を回しかけて蓋をする','酒を回しかけて蓋をする。',null), (3,'中火で8分蒸す','中火で8分蒸す。',null), (4,'ポン酢とごま油','ポン酢とごま油、白ごまをかける。','野菜の水分で蒸すので水は不要。')) as v(step_number, title, description, tips);

-- 13. 鶏団子と白菜の煮物
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鶏団子と白菜の煮物', '団子はスプーン2本で丸めると手が汚れない。', 25, 1, 'japanese', 'master', 'とりだんごとはくさいのにもの', 'main', 'easy'
  where not exists (select 1 from recipes where name = '鶏団子と白菜の煮物')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('鶏ひき肉','g',120::numeric,null), ('白菜','g',200::numeric,null), ('長ねぎ','cm',10::numeric,null), ('しょうが','かけ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'鶏ひき肉に刻んだ長ねぎ','鶏ひき肉に刻んだ長ねぎ、生姜、片栗粉、塩を混ぜる。（調味料: だし汁250ml、しょうゆ大さじ1.5、みりん大さじ1、片栗粉大さじ1、塩少々）',null), (2,'だし汁を沸かし','だし汁を沸かし、団子を丸めて入れる。',null), (3,'白菜を加えて10分煮る','白菜を加えて10分煮る。',null), (4,'しょうゆとみりんで味を整える','しょうゆとみりんで味を整える。','団子はスプーン2本で丸めると手が汚れない。')) as v(step_number, title, description, tips);

-- 14. れんこんのはさみ焼き
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'れんこんのはさみ焼き', 'れんこんは酢水にさらすと変色しにくい。', 25, 1, 'japanese', 'master', 'れんこんのはさみやき', 'main', 'easy'
  where not exists (select 1 from recipes where name = 'れんこんのはさみ焼き')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('れんこん','g',100::numeric,null), ('鶏ひき肉','g',100::numeric,null), ('長ねぎ','cm',5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'れんこんを5mm厚さに切り','れんこんを5mm厚さに切り、片栗粉をまぶす。（調味料: しょうゆ大さじ1、みりん大さじ1、砂糖小さじ1、片栗粉大さじ1、生姜チューブ1cm）',null), (2,'鶏ひき肉に長ねぎと生姜を混ぜ','鶏ひき肉に長ねぎと生姜を混ぜ、れんこんで挟む。',null), (3,'フライパンで両面を焼く','フライパンで両面を焼く。',null), (4,'調味料を絡める','調味料を絡める。','れんこんは酢水にさらすと変色しにくい。')) as v(step_number, title, description, tips);

-- 15. 小松菜と油揚げの煮浸し
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '小松菜と油揚げの煮浸し', '油揚げは熱湯をかけると油抜きできる。', 10, 1, 'japanese', 'master', 'こまつなとあぶらあげのにびたし', 'side', 'easy'
  where not exists (select 1 from recipes where name = '小松菜と油揚げの煮浸し')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('小松菜','株',2::numeric,null), ('油揚げ','枚',0.5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'小松菜と油揚げを切る','小松菜と油揚げを切る。（調味料: だし汁100ml、しょうゆ小さじ2、みりん小さじ2）',null), (2,'鍋にだし汁と調味料を沸かす','鍋にだし汁と調味料を沸かす。',null), (3,'油揚げと小松菜の茎を先に煮る','油揚げと小松菜の茎を先に煮る。',null), (4,'葉を加えて1分煮る','葉を加えて1分煮る。','油揚げは熱湯をかけると油抜きできる。')) as v(step_number, title, description, tips);

-- 16. ブロッコリーのごまマヨ和え
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ブロッコリーのごまマヨ和え', 'ブロッコリーは水気をよく切ると味がぼやけない。', 10, 1, 'japanese', 'master', 'ぶろっこりーのごままよあえ', 'side', 'easy'
  where not exists (select 1 from recipes where name = 'ブロッコリーのごまマヨ和え')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('ブロッコリー','g',100::numeric,null), ('卵','個',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'ブロッコリーを小房に分けてゆ','ブロッコリーを小房に分けてゆでる。（調味料: マヨネーズ大さじ1.5、すりごま大さじ1、しょうゆ小さじ1、砂糖小さじ1/2）',null), (2,'ゆで卵を粗く刻む','ゆで卵を粗く刻む。',null), (3,'調味料を混ぜる','調味料を混ぜる。',null), (4,'ブロッコリーと卵を和える','ブロッコリーと卵を和える。','ブロッコリーは水気をよく切ると味がぼやけない。')) as v(step_number, title, description, tips);

-- 17. かぼちゃのバター焼き
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'かぼちゃのバター焼き', 'レンジ加熱で焼き時間が短くなる。', 15, 1, 'japanese', 'master', 'かぼちゃのばたーやき', 'side', 'easy'
  where not exists (select 1 from recipes where name = 'かぼちゃのバター焼き')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('かぼちゃ','g',150::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'かぼちゃを薄切りにする','かぼちゃを薄切りにする。（調味料: バター10g、砂糖小さじ1、しょうゆ小さじ1、塩少々）',null), (2,'電子レンジで3分加熱する','電子レンジで3分加熱する。',null), (3,'フライパンでバターを溶かし','フライパンでバターを溶かし、両面を焼く。',null), (4,'砂糖としょうゆを絡める','砂糖としょうゆを絡める。','レンジ加熱で焼き時間が短くなる。')) as v(step_number, title, description, tips);

-- 18. さつまいもの甘煮
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'さつまいもの甘煮', 'レモン汁で色よく仕上がる。', 20, 1, 'japanese', 'master', 'さつまいものあまに', 'side', 'easy'
  where not exists (select 1 from recipes where name = 'さつまいもの甘煮')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('さつまいも','g',150::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'さつまいもを輪切りにして水に','さつまいもを輪切りにして水にさらす。（調味料: 水150ml、砂糖大さじ1.5、しょうゆ小さじ1、みりん大さじ1、レモン汁小さじ1）',null), (2,'鍋に調味料とさつまいもを入れ','鍋に調味料とさつまいもを入れる。',null), (3,'落とし蓋をして12分煮る','落とし蓋をして12分煮る。',null), (4,'煮汁が少なくなるまで煮詰める','煮汁が少なくなるまで煮詰める。','レモン汁で色よく仕上がる。')) as v(step_number, title, description, tips);

-- 19. れんこんのきんぴら
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'れんこんのきんぴら', 'れんこんの食感を残すため炒めすぎない。', 15, 1, 'japanese', 'master', 'れんこんのきんぴら', 'side', 'easy'
  where not exists (select 1 from recipes where name = 'れんこんのきんぴら')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('れんこん','g',120::numeric,null), ('にんじん','本',0.25::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'れんこんとにんじんを細切りに','れんこんとにんじんを細切りにする。（調味料: しょうゆ大さじ1、みりん大さじ1、砂糖小さじ1、ごま油小さじ2、白ごま適量、唐辛子少々）',null), (2,'ごま油で炒める','ごま油で炒める。',null), (3,'調味料を加えて汁気がなくなる','調味料を加えて汁気がなくなるまで炒める。',null), (4,'白ごまを振る','白ごまを振る。','れんこんの食感を残すため炒めすぎない。')) as v(step_number, title, description, tips);

-- 20. きのこのマリネ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'きのこのマリネ', '冷蔵庫で2〜3日保存できる作り置き向き。', 15, 1, 'japanese', 'master', 'きのこのまりね', 'side', 'easy'
  where not exists (select 1 from recipes where name = 'きのこのマリネ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('しめじ','g',100::numeric,null), ('えのき','g',100::numeric,null), ('玉ねぎ','個',0.25::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'きのこをほぐし','きのこをほぐし、玉ねぎを薄切りにする。（調味料: 酢大さじ2、オリーブ油大さじ1、砂糖小さじ2、塩小さじ1/3、黒こしょう少々）',null), (2,'きのこを電子レンジで3分加熱','きのこを電子レンジで3分加熱する。',null), (3,'調味料を混ぜる','調味料を混ぜる。',null), (4,'きのこと玉ねぎを和えて10分','きのこと玉ねぎを和えて10分置く。','冷蔵庫で2〜3日保存できる作り置き向き。')) as v(step_number, title, description, tips);

-- 21. キャベツのごま和え
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'キャベツのごま和え', '水気をしっかり絞ると味が濃く決まる。', 10, 1, 'japanese', 'master', 'きゃべつのごまあえ', 'side', 'easy'
  where not exists (select 1 from recipes where name = 'キャベツのごま和え')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('キャベツ','g',200::numeric,null), ('にんじん','本',0.25::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'キャベツとにんじんを細切りに','キャベツとにんじんを細切りにする。（調味料: すりごま大さじ2、しょうゆ大さじ1、砂糖小さじ2、酢小さじ1）',null), (2,'電子レンジで3分加熱する','電子レンジで3分加熱する。',null), (3,'水気を絞る','水気を絞る。',null), (4,'調味料で和える','調味料で和える。','水気をしっかり絞ると味が濃く決まる。')) as v(step_number, title, description, tips);

-- 22. オクラの梅和え
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'オクラの梅和え', 'ゆですぎないと食感が残る。', 10, 1, 'japanese', 'master', 'おくらのうめあえ', 'side', 'easy'
  where not exists (select 1 from recipes where name = 'オクラの梅和え')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('オクラ','本',6::numeric,null), ('梅干し','個',1::numeric,null), ('かつお節',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'オクラに塩を振って板ずりする','オクラに塩を振って板ずりする。（調味料: しょうゆ小さじ1、みりん小さじ1、塩少々）',null), (2,'1分ゆでて斜め切りにする','1分ゆでて斜め切りにする。',null), (3,'たたいた梅干しと調味料で和え','たたいた梅干しと調味料で和える。',null), (4,'かつお節をのせる','かつお節をのせる。','ゆですぎないと食感が残る。')) as v(step_number, title, description, tips);

-- 23. じゃがいもの塩バター炒め
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'じゃがいもの塩バター炒め', '水にさらすとシャキッとした食感になる。', 15, 1, 'japanese', 'master', 'じゃがいものしおばたーいため', 'side', 'easy'
  where not exists (select 1 from recipes where name = 'じゃがいもの塩バター炒め')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('じゃがいも','個',2::numeric,null), ('ベーコン','g',30::numeric,null), ('パセリ',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'じゃがいもを細切りにして水に','じゃがいもを細切りにして水にさらす。（調味料: バター10g、塩小さじ1/3、黒こしょう少々）',null), (2,'電子レンジで3分加熱する','電子レンジで3分加熱する。',null), (3,'ベーコンと一緒にバターで炒め','ベーコンと一緒にバターで炒める。',null), (4,'塩こしょうで味を整える','塩こしょうで味を整える。','水にさらすとシャキッとした食感になる。')) as v(step_number, title, description, tips);

-- 24. 玉ねぎのレンジ蒸しポン酢
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '玉ねぎのレンジ蒸しポン酢', '丸ごと蒸すと甘みが引き立つ。', 10, 1, 'japanese', 'master', 'たまねぎのれんじむしぽんず', 'side', 'easy'
  where not exists (select 1 from recipes where name = '玉ねぎのレンジ蒸しポン酢')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('玉ねぎ','個',1::numeric,null), ('かつお節',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'玉ねぎに切り込みを入れる','玉ねぎに切り込みを入れる。（調味料: ポン酢しょうゆ大さじ1.5、ごま油小さじ1）',null), (2,'ラップをして電子レンジで5分','ラップをして電子レンジで5分加熱する。',null), (3,'ポン酢とごま油をかける','ポン酢とごま油をかける。',null), (4,'かつお節をのせる','かつお節をのせる。','丸ごと蒸すと甘みが引き立つ。')) as v(step_number, title, description, tips);

-- 25. 豆苗とにんにくの炒め物
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '豆苗とにんにくの炒め物', '豆苗は炒めすぎると水っぽくなるので短時間で。', 10, 1, 'japanese', 'master', 'とうみょうとにんにくのいためもの', 'side', 'easy'
  where not exists (select 1 from recipes where name = '豆苗とにんにくの炒め物')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('豆苗','パック',1::numeric,null), ('にんにく','かけ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'豆苗を半分に切る','豆苗を半分に切る。（調味料: ごま油小さじ2、塩小さじ1/3、鶏がらスープの素小さじ1/2）',null), (2,'ごま油でにんにくを炒める','ごま油でにんにくを炒める。',null), (3,'豆苗を加えて強火でさっと炒め','豆苗を加えて強火でさっと炒める。',null), (4,'塩と鶏がらスープの素で味付け','塩と鶏がらスープの素で味付けする。','豆苗は炒めすぎると水っぽくなるので短時間で。')) as v(step_number, title, description, tips);

-- 26. 長芋のバター醤油焼き
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '長芋のバター醤油焼き', '皮付きのまま焼くと香ばしい。', 10, 1, 'japanese', 'master', 'ながいものばたーしょうゆやき', 'side', 'easy'
  where not exists (select 1 from recipes where name = '長芋のバター醤油焼き')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('長芋','g',150::numeric,null), ('青のり',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'長芋を1cm厚さに切る','長芋を1cm厚さに切る。（調味料: バター10g、しょうゆ小さじ2、塩少々）',null), (2,'フライパンでバターを溶かし','フライパンでバターを溶かし、両面を焼く。',null), (3,'しょうゆを回しかける','しょうゆを回しかける。',null), (4,'青のりを振る','青のりを振る。','皮付きのまま焼くと香ばしい。')) as v(step_number, title, description, tips);

-- 27. 白菜と豚こま肉のスープ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '白菜と豚こま肉のスープ', '生姜を入れると体が温まる。', 15, 1, 'japanese', 'master', 'はくさいとぶたこまにくのすーぷ', 'soup', 'easy'
  where not exists (select 1 from recipes where name = '白菜と豚こま肉のスープ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('白菜','g',200::numeric,null), ('豚こま切れ肉','g',80::numeric,null), ('長ねぎ','cm',5::numeric,null), ('しょうが','かけ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'白菜をざく切りにする','白菜をざく切りにする。（調味料: 水400ml、鶏がらスープの素小さじ2、しょうゆ小さじ1、ごま油小さじ1、塩こしょう少々）',null), (2,'鍋で豚こま肉と生姜を炒める','鍋で豚こま肉と生姜を炒める。',null), (3,'水と白菜を加えて8分煮る','水と白菜を加えて8分煮る。',null), (4,'調味料で味を整え','調味料で味を整え、長ねぎを散らす。','生姜を入れると体が温まる。')) as v(step_number, title, description, tips);

-- 28. 豆腐とわかめのすまし汁
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '豆腐とわかめのすまし汁', 'わかめは煮すぎないと色がきれい。', 10, 1, 'japanese', 'master', 'とうふとわかめのすましじる', 'soup', 'easy'
  where not exists (select 1 from recipes where name = '豆腐とわかめのすまし汁')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('絹豆腐','丁',0.5::numeric,null), ('わかめ','大さじ',1::numeric,null), ('長ねぎ','cm',5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'わかめを水で戻す','わかめを水で戻す。（調味料: だし汁400ml、しょうゆ小さじ2、みりん小さじ1、塩少々）',null), (2,'だし汁を沸かし','だし汁を沸かし、豆腐を入れる。',null), (3,'わかめを加えて調味する','わかめを加えて調味する。',null), (4,'長ねぎを散らす','長ねぎを散らす。','わかめは煮すぎないと色がきれい。')) as v(step_number, title, description, tips);

-- 29. きのこの味噌汁
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'きのこの味噌汁', '味噌は沸騰させないと香りが飛びにくい。', 10, 1, 'japanese', 'master', 'きのこのみそしる', 'soup', 'easy'
  where not exists (select 1 from recipes where name = 'きのこの味噌汁')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('しめじ','g',50::numeric,null), ('えのき','g',50::numeric,null), ('油揚げ','枚',0.5::numeric,null), ('長ねぎ','cm',5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'きのこをほぐし','きのこをほぐし、油揚げを細切りにする。（調味料: だし汁400ml、味噌大さじ1.5）',null), (2,'だし汁できのこと油揚げを煮る','だし汁できのこと油揚げを煮る。',null), (3,'火を止めて味噌を溶き入れる','火を止めて味噌を溶き入れる。',null), (4,'長ねぎを散らす','長ねぎを散らす。','味噌は沸騰させないと香りが飛びにくい。')) as v(step_number, title, description, tips);

-- 30. キャベツと卵のスープ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'キャベツと卵のスープ', '卵は沸騰したスープに入れるとふんわりする。', 10, 1, 'japanese', 'master', 'きゃべつとたまごのすーぷ', 'soup', 'easy'
  where not exists (select 1 from recipes where name = 'キャベツと卵のスープ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('キャベツ','g',150::numeric,null), ('卵','個',1::numeric,null), ('ベーコン','g',30::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'キャベツをざく切りにし','キャベツをざく切りにし、ベーコンを切る。（調味料: 水400ml、コンソメ小さじ2、塩こしょう少々）',null), (2,'水とコンソメで5分煮る','水とコンソメで5分煮る。',null), (3,'溶き卵を回し入れる','溶き卵を回し入れる。',null), (4,'塩こしょうで味を整える','塩こしょうで味を整える。','卵は沸騰したスープに入れるとふんわりする。')) as v(step_number, title, description, tips);

-- 31. 大根と油揚げの味噌汁
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '大根と油揚げの味噌汁', '大根は薄く切ると早く火が通る。', 15, 1, 'japanese', 'master', 'だいこんとあぶらあげのみそしる', 'soup', 'easy'
  where not exists (select 1 from recipes where name = '大根と油揚げの味噌汁')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('大根','g',100::numeric,null), ('油揚げ','枚',0.5::numeric,null), ('長ねぎ','cm',5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'大根をいちょう切りにする','大根をいちょう切りにする。（調味料: だし汁400ml、味噌大さじ1.5）',null), (2,'だし汁で大根を8分煮る','だし汁で大根を8分煮る。',null), (3,'油揚げを加えて2分煮る','油揚げを加えて2分煮る。',null), (4,'味噌を溶き入れ','味噌を溶き入れ、長ねぎを散らす。','大根は薄く切ると早く火が通る。')) as v(step_number, title, description, tips);

-- 32. もやしとニラのスープ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'もやしとニラのスープ', 'ニラは最後に入れると香りが残る。', 10, 1, 'japanese', 'master', 'もやしとにらのすーぷ', 'soup', 'easy'
  where not exists (select 1 from recipes where name = 'もやしとニラのスープ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('もやし','g',100::numeric,null), ('ニラ','束',0.5::numeric,null), ('卵','個',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'もやしとニラを切る','もやしとニラを切る。（調味料: 水400ml、鶏がらスープの素小さじ2、しょうゆ小さじ1、ごま油小さじ1、塩こしょう少々）',null), (2,'水と鶏がらスープの素を沸かし','水と鶏がらスープの素を沸かし、もやしを煮る。',null), (3,'ニラと溶き卵を加える','ニラと溶き卵を加える。',null), (4,'調味料で味を整える','調味料で味を整える。','ニラは最後に入れると香りが残る。')) as v(step_number, title, description, tips);

-- 33. さつまいもの味噌汁
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'さつまいもの味噌汁', 'さつまいもの甘みでほっとする味になる。', 15, 1, 'japanese', 'master', 'さつまいものみそしる', 'soup', 'easy'
  where not exists (select 1 from recipes where name = 'さつまいもの味噌汁')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('さつまいも','g',100::numeric,null), ('玉ねぎ','個',0.25::numeric,null), ('長ねぎ','cm',5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'さつまいもを半月切りにして水','さつまいもを半月切りにして水にさらす。（調味料: だし汁400ml、味噌大さじ1.5）',null), (2,'だし汁でさつまいもと玉ねぎを','だし汁でさつまいもと玉ねぎを10分煮る。',null), (3,'味噌を溶き入れる','味噌を溶き入れる。',null), (4,'長ねぎを散らす','長ねぎを散らす。','さつまいもの甘みでほっとする味になる。')) as v(step_number, title, description, tips);

-- 34. 小松菜と豆腐の味噌汁
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '小松菜と豆腐の味噌汁', '小松菜は火が通りやすいので短時間で。', 10, 1, 'japanese', 'master', 'こまつなととうふのみそしる', 'soup', 'easy'
  where not exists (select 1 from recipes where name = '小松菜と豆腐の味噌汁')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('小松菜','株',2::numeric,null), ('絹豆腐','丁',0.5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'小松菜を4cm長さに切る','小松菜を4cm長さに切る。（調味料: だし汁400ml、味噌大さじ1.5）',null), (2,'だし汁を沸かし','だし汁を沸かし、豆腐と小松菜の茎を入れる。',null), (3,'葉を加えて1分煮る','葉を加えて1分煮る。',null), (4,'味噌を溶き入れる','味噌を溶き入れる。','小松菜は火が通りやすいので短時間で。')) as v(step_number, title, description, tips);

-- 35. 白菜と春雨のスープ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '白菜と春雨のスープ', '春雨はスープを吸うので水分は多めに。', 15, 1, 'japanese', 'master', 'はくさいとはるさめのすーぷ', 'soup', 'easy'
  where not exists (select 1 from recipes where name = '白菜と春雨のスープ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('白菜','g',150::numeric,null), ('春雨','g',30::numeric,null), ('豚こま切れ肉','g',50::numeric,null), ('にんじん','本',0.25::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'白菜とにんじんを切る','白菜とにんじんを切る。（調味料: 水450ml、鶏がらスープの素小さじ2、しょうゆ小さじ2、ごま油小さじ1、塩こしょう少々）',null), (2,'鍋で豚こま肉を炒める','鍋で豚こま肉を炒める。',null), (3,'水と野菜を加えて8分煮る','水と野菜を加えて8分煮る。',null), (4,'春雨を加えて3分煮て調味する','春雨を加えて3分煮て調味する。','春雨はスープを吸うので水分は多めに。')) as v(step_number, title, description, tips);

-- 36. 白菜の豆乳スープ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '白菜の豆乳スープ', '豆乳は沸騰させすぎると分離しやすい。', 15, 1, 'japanese', 'master', 'はくさいのとうにゅうすーぷ', 'soup', 'easy'
  where not exists (select 1 from recipes where name = '白菜の豆乳スープ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('白菜','g',200::numeric,null), ('ベーコン','g',40::numeric,null), ('しめじ','g',50::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'白菜とベーコン','白菜とベーコン、しめじを切る。（調味料: 水200ml、豆乳200ml、コンソメ小さじ2、塩こしょう少々、バター5g）',null), (2,'バターでベーコンとしめじを炒','バターでベーコンとしめじを炒める。',null), (3,'水と白菜','水と白菜、コンソメで8分煮る。',null), (4,'豆乳を加えて温め','豆乳を加えて温め、塩こしょうで整える。','豆乳は沸騰させすぎると分離しやすい。')) as v(step_number, title, description, tips);

-- 37. カツ丼
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'カツ丼', '卵は半熟で止めるととろっと仕上がる。', 25, 1, 'japanese', 'master', 'かつどん', 'donburi', 'easy'
  where not exists (select 1 from recipes where name = 'カツ丼')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('豚ロース','g',100::numeric,null), ('玉ねぎ','個',0.25::numeric,null), ('卵','個',2::numeric,null), ('米','膳',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'豚肉に衣をつけて揚げ焼きする','豚肉に衣をつけて揚げ焼きする。（調味料: だし汁100ml、しょうゆ大さじ1.5、みりん大さじ1.5、砂糖小さじ2、小麦粉・卵・パン粉適量、サラダ油適量）',null), (2,'鍋で玉ねぎをだし汁と調味料で','鍋で玉ねぎをだし汁と調味料で煮る。',null), (3,'カツをのせて溶き卵を回し入れ','カツをのせて溶き卵を回し入れ、蓋をして1分蒸らす。',null), (4,'ご飯にのせる','ご飯にのせる。','卵は半熟で止めるととろっと仕上がる。')) as v(step_number, title, description, tips);

-- 38. 焼き鳥丼
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '焼き鳥丼', 'タレを少し煮詰めるとご飯によく合う。', 20, 1, 'japanese', 'master', 'やきとりどん', 'donburi', 'easy'
  where not exists (select 1 from recipes where name = '焼き鳥丼')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('鶏もも肉','g',150::numeric,null), ('長ねぎ','本',0.5::numeric,null), ('米','膳',1::numeric,null), ('海苔',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'鶏もも肉と長ねぎを一口大に切','鶏もも肉と長ねぎを一口大に切る。（調味料: しょうゆ大さじ2、みりん大さじ2、砂糖大さじ1、酒大さじ1）',null), (2,'フライパンで焼き色をつける','フライパンで焼き色をつける。',null), (3,'調味料を加えて照りが出るまで','調味料を加えて照りが出るまで煮絡める。',null), (4,'ご飯にのせて刻みのりを散らす','ご飯にのせて刻みのりを散らす。','タレを少し煮詰めるとご飯によく合う。')) as v(step_number, title, description, tips);

-- 39. 鮭と卵の二色丼
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鮭と卵の二色丼', '鮭フレークは温めると香りが立つ。', 15, 1, 'japanese', 'master', 'さけとたまごのにしょくどん', 'donburi', 'easy'
  where not exists (select 1 from recipes where name = '鮭と卵の二色丼')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('鮭フレーク','g',50::numeric,null), ('卵','個',2::numeric,null), ('米','膳',1::numeric,null), ('小ねぎ',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'卵に砂糖と塩を混ぜる','卵に砂糖と塩を混ぜる。（調味料: 砂糖小さじ2、塩少々、サラダ油小さじ1）',null), (2,'フライパンで炒り卵を作る','フライパンで炒り卵を作る。',null), (3,'ご飯に鮭フレークと炒り卵を半','ご飯に鮭フレークと炒り卵を半分ずつのせる。',null), (4,'青ねぎを散らす','青ねぎを散らす。','鮭フレークは温めると香りが立つ。')) as v(step_number, title, description, tips);

-- 40. 麻婆なす丼
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '麻婆なす丼', 'なすは油を吸うので、最初にレンジ加熱すると油が少なくて済む。', 20, 1, 'japanese', 'master', 'まーぼーなすどん', 'donburi', 'easy'
  where not exists (select 1 from recipes where name = '麻婆なす丼')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('なす','本',2::numeric,null), ('豚ひき肉','g',80::numeric,null), ('長ねぎ','cm',10::numeric,null), ('米','膳',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'なすを乱切りにして炒める','なすを乱切りにして炒める。（調味料: 豆板醤小さじ1、甜麺醤大さじ1、しょうゆ小さじ2、酒大さじ1、水100ml、片栗粉小さじ2、ごま油小さじ2）',null), (2,'豚ひき肉と長ねぎを加えて炒め','豚ひき肉と長ねぎを加えて炒める。',null), (3,'調味料と水を加えて煮る','調味料と水を加えて煮る。',null), (4,'水溶き片栗粉でとろみをつけ','水溶き片栗粉でとろみをつけ、ご飯にのせる。','なすは油を吸うので、最初にレンジ加熱すると油が少なくて済む。')) as v(step_number, title, description, tips);

-- 41. さば缶の味噌丼
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'さば缶の味噌丼', '缶詰を使うので包丁いらずで速い。', 10, 1, 'japanese', 'master', 'さばかんのみそどん', 'donburi', 'easy'
  where not exists (select 1 from recipes where name = 'さば缶の味噌丼')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('さば缶','缶',1::numeric,null), ('長ねぎ','cm',5::numeric,null), ('米','膳',1::numeric,null), ('青じそ','枚',2::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'さば缶を汁ごとフライパンで温','さば缶を汁ごとフライパンで温める。（調味料: しょうゆ小さじ1、みりん小さじ1、白ごま適量）',null), (2,'しょうゆとみりんを加えて軽く','しょうゆとみりんを加えて軽く煮詰める。',null), (3,'ご飯にのせる','ご飯にのせる。',null), (4,'長ねぎ','長ねぎ、大葉、白ごまを散らす。','缶詰を使うので包丁いらずで速い。')) as v(step_number, title, description, tips);

-- 42. 豆腐とひき肉のあんかけ丼
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '豆腐とひき肉のあんかけ丼', '豆腐は大きめに崩すと食べごたえが出る。', 15, 1, 'japanese', 'master', 'とうふとひきにくのあんかけどん', 'donburi', 'easy'
  where not exists (select 1 from recipes where name = '豆腐とひき肉のあんかけ丼')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('木綿豆腐','丁',0.5::numeric,null), ('鶏ひき肉','g',80::numeric,null), ('長ねぎ','cm',5::numeric,null), ('米','膳',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'鶏ひき肉を炒める','鶏ひき肉を炒める。（調味料: だし汁150ml、しょうゆ大さじ1、みりん大さじ1、砂糖小さじ1、生姜チューブ1cm、片栗粉小さじ2）',null), (2,'だし汁と調味料','だし汁と調味料、豆腐を加えて煮る。',null), (3,'水溶き片栗粉でとろみをつける','水溶き片栗粉でとろみをつける。',null), (4,'ご飯にかけ','ご飯にかけ、長ねぎを散らす。','豆腐は大きめに崩すと食べごたえが出る。')) as v(step_number, title, description, tips);

-- 43. かき揚げ丼
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'かき揚げ丼', '衣は混ぜすぎないとサクッと揚がる。', 25, 1, 'japanese', 'master', 'かきあげどん', 'donburi', 'easy'
  where not exists (select 1 from recipes where name = 'かき揚げ丼')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('玉ねぎ','個',0.5::numeric,null), ('にんじん','本',0.25::numeric,null), ('えび','g',50::numeric,null), ('米','膳',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'野菜を細切りにし','野菜を細切りにし、えびと混ぜる。（調味料: 小麦粉大さじ4、水大さじ3、しょうゆ大さじ2、みりん大さじ2、砂糖大さじ1、サラダ油適量）',null), (2,'小麦粉と水を加えて衣を絡める','小麦粉と水を加えて衣を絡める。',null), (3,'フライパンで揚げ焼きする','フライパンで揚げ焼きする。',null), (4,'温めたタレをくぐらせてご飯に','温めたタレをくぐらせてご飯にのせる。','衣は混ぜすぎないとサクッと揚がる。')) as v(step_number, title, description, tips);

-- 44. うな丼風なす丼
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'うな丼風なす丼', 'なすをとろっと焼くと、うなぎ風の食感になる。', 20, 1, 'japanese', 'master', 'うなどんふうなすどん', 'donburi', 'easy'
  where not exists (select 1 from recipes where name = 'うな丼風なす丼')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('なす','本',2::numeric,null), ('米','膳',1::numeric,null), ('山椒',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'なすを縦半分に切り','なすを縦半分に切り、皮に切り込みを入れる。（調味料: しょうゆ大さじ2、みりん大さじ2、砂糖大さじ1、酒大さじ1、片栗粉大さじ1、サラダ油大さじ2）',null), (2,'電子レンジで3分加熱する','電子レンジで3分加熱する。',null), (3,'片栗粉をまぶして焼く','片栗粉をまぶして焼く。',null), (4,'調味料を煮絡めてご飯にのせ','調味料を煮絡めてご飯にのせ、山椒を振る。','なすをとろっと焼くと、うなぎ風の食感になる。')) as v(step_number, title, description, tips);

-- 45. 塩焼きそば
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '塩焼きそば', '麺は先に焼き目をつけると香ばしい。', 15, 1, 'japanese', 'master', 'しおやきそば', 'noodle', 'easy'
  where not exists (select 1 from recipes where name = '塩焼きそば')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('焼きそば麺','玉',1::numeric,null), ('豚こま切れ肉','g',80::numeric,null), ('キャベツ','g',100::numeric,null), ('もやし','g',100::numeric,null), ('にんじん','本',0.25::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'麺を電子レンジで温めてほぐす','麺を電子レンジで温めてほぐす。（調味料: 鶏がらスープの素小さじ2、酒大さじ1、塩こしょう少々、ごま油小さじ2、レモン汁小さじ1）',null), (2,'豚こま肉と野菜を炒める','豚こま肉と野菜を炒める。',null), (3,'麺を加えて調味料で味付けする','麺を加えて調味料で味付けする。',null), (4,'レモン汁をかけて仕上げる','レモン汁をかけて仕上げる。','麺は先に焼き目をつけると香ばしい。')) as v(step_number, title, description, tips);

-- 46. あんかけ焼きそば
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'あんかけ焼きそば', '麺をカリッと焼くとあんとの食感の対比が楽しい。', 20, 1, 'japanese', 'master', 'あんかけやきそば', 'noodle', 'easy'
  where not exists (select 1 from recipes where name = 'あんかけ焼きそば')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('焼きそば麺','玉',1::numeric,null), ('白菜','g',150::numeric,null), ('豚こま切れ肉','g',80::numeric,null), ('にんじん','本',0.25::numeric,null), ('きくらげ',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'麺をフライパンで両面焼いて皿','麺をフライパンで両面焼いて皿に盛る。（調味料: 水200ml、鶏がらスープの素小さじ2、しょうゆ大さじ1、オイスターソース小さじ2、片栗粉大さじ1、ごま油小さじ2）',null), (2,'豚こま肉と野菜を炒める','豚こま肉と野菜を炒める。',null), (3,'水と調味料を加えて煮る','水と調味料を加えて煮る。',null), (4,'とろみをつけて麺にかける','とろみをつけて麺にかける。','麺をカリッと焼くとあんとの食感の対比が楽しい。')) as v(step_number, title, description, tips);

-- 47. 鶏塩うどん
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鶏塩うどん', '鶏むね肉は薄切りだとすぐ火が通る。', 15, 1, 'japanese', 'master', 'とりしおうどん', 'noodle', 'easy'
  where not exists (select 1 from recipes where name = '鶏塩うどん')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('うどん','玉',1::numeric,null), ('鶏むね肉','g',80::numeric,null), ('長ねぎ','cm',10::numeric,null), ('白菜','g',100::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'鶏むね肉を薄切りにする','鶏むね肉を薄切りにする。（調味料: 水400ml、鶏がらスープの素小さじ2、酒大さじ1、塩小さじ1/3、ごま油小さじ1、黒こしょう少々）',null), (2,'水と鶏がらスープの素を沸かし','水と鶏がらスープの素を沸かし、鶏肉と白菜を煮る。',null), (3,'うどんを加えて温める','うどんを加えて温める。',null), (4,'塩で味を整え','塩で味を整え、長ねぎとごま油を加える。','鶏むね肉は薄切りだとすぐ火が通る。')) as v(step_number, title, description, tips);

-- 48. きつねうどん
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'きつねうどん', '油揚げは煮汁を含ませるとジューシーになる。', 15, 1, 'japanese', 'master', 'きつねうどん', 'noodle', 'easy'
  where not exists (select 1 from recipes where name = 'きつねうどん')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('うどん','玉',1::numeric,null), ('油揚げ','枚',1::numeric,null), ('長ねぎ','cm',5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'油揚げを甘辛く煮る','油揚げを甘辛く煮る。（調味料: だし汁400ml、しょうゆ大さじ2、みりん大さじ2、砂糖大さじ1）',null), (2,'だし汁にしょうゆとみりんを加','だし汁にしょうゆとみりんを加えて温める。',null), (3,'うどんをゆでて器に入れる','うどんをゆでて器に入れる。',null), (4,'つゆを注ぎ','つゆを注ぎ、油揚げと長ねぎをのせる。','油揚げは煮汁を含ませるとジューシーになる。')) as v(step_number, title, description, tips);

-- 49. カレーうどん
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'カレーうどん', '残りカレーでも作れる。', 20, 1, 'japanese', 'master', 'かれーうどん', 'noodle', 'easy'
  where not exists (select 1 from recipes where name = 'カレーうどん')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('うどん','玉',1::numeric,null), ('豚こま切れ肉','g',80::numeric,null), ('玉ねぎ','個',0.25::numeric,null), ('長ねぎ','cm',10::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'豚こま肉と玉ねぎを炒める','豚こま肉と玉ねぎを炒める。（調味料: だし汁350ml、カレールウ1かけ、しょうゆ小さじ2、みりん小さじ2）',null), (2,'だし汁を加えて煮る','だし汁を加えて煮る。',null), (3,'カレールウを溶かし','カレールウを溶かし、しょうゆとみりんで整える。',null), (4,'うどんを加えて温め','うどんを加えて温め、長ねぎを散らす。','残りカレーでも作れる。')) as v(step_number, title, description, tips);

-- 50. ごまダレ冷やしうどん
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ごまダレ冷やしうどん', 'うどんは氷水でしめるとコシが出る。', 15, 1, 'japanese', 'master', 'ごまだれひやしうどん', 'noodle', 'easy'
  where not exists (select 1 from recipes where name = 'ごまダレ冷やしうどん')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('うどん','玉',1::numeric,null), ('きゅうり','本',0.5::numeric,null), ('トマト','個',0.5::numeric,null), ('卵','個',1::numeric,null), ('ツナ缶','缶',0.5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'うどんをゆでて冷水でしめる','うどんをゆでて冷水でしめる。（調味料: すりごま大さじ2、しょうゆ大さじ1.5、酢大さじ1、砂糖小さじ2、水大さじ2、ごま油小さじ1）',null), (2,'きゅうりとトマトを切る','きゅうりとトマトを切る。',null), (3,'ごまダレを混ぜる','ごまダレを混ぜる。',null), (4,'うどんに具材をのせ','うどんに具材をのせ、タレをかける。','うどんは氷水でしめるとコシが出る。')) as v(step_number, title, description, tips);

-- 51. そうめんチャンプルー
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'そうめんチャンプルー', 'そうめんは短めにゆでると炒めても伸びにくい。', 15, 1, 'japanese', 'master', 'そうめんちゃんぷるー', 'noodle', 'easy'
  where not exists (select 1 from recipes where name = 'そうめんチャンプルー')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('そうめん','束',2::numeric,null), ('豚こま切れ肉','g',80::numeric,null), ('キャベツ','g',100::numeric,null), ('にんじん','本',0.25::numeric,null), ('卵','個',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'そうめんを硬めにゆでて水洗い','そうめんを硬めにゆでて水洗いする。（調味料: しょうゆ大さじ1、酒大さじ1、塩こしょう少々、ごま油小さじ2、かつお節適量）',null), (2,'豚こま肉と野菜を炒める','豚こま肉と野菜を炒める。',null), (3,'そうめんと溶き卵を加えて炒め','そうめんと溶き卵を加えて炒める。',null), (4,'調味料で味付けし','調味料で味付けし、かつお節をのせる。','そうめんは短めにゆでると炒めても伸びにくい。')) as v(step_number, title, description, tips);

-- 52. 卵とじにゅうめん
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '卵とじにゅうめん', '寒い日や体調が悪い日にやさしい味。', 15, 1, 'japanese', 'master', 'たまごとじにゅうめん', 'noodle', 'easy'
  where not exists (select 1 from recipes where name = '卵とじにゅうめん')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('そうめん','束',2::numeric,null), ('卵','個',1::numeric,null), ('しいたけ','枚',2::numeric,null), ('長ねぎ','cm',5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'だし汁を沸かし','だし汁を沸かし、しいたけを煮る。（調味料: だし汁450ml、しょうゆ大さじ1.5、みりん大さじ1、塩少々）',null), (2,'そうめんを加えて2分煮る','そうめんを加えて2分煮る。',null), (3,'溶き卵を回し入れる','溶き卵を回し入れる。',null), (4,'長ねぎを散らす','長ねぎを散らす。','寒い日や体調が悪い日にやさしい味。')) as v(step_number, title, description, tips);

-- 53. ツナとキャベツの和風パスタ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ツナとキャベツの和風パスタ', 'ゆで汁を少し入れると味がなじむ。', 15, 1, 'western', 'master', 'つなときゃべつのわふうぱすた', 'pasta', 'easy'
  where not exists (select 1 from recipes where name = 'ツナとキャベツの和風パスタ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('パスタ','g',80::numeric,null), ('ツナ缶','缶',1::numeric,null), ('キャベツ','g',150::numeric,null), ('にんにく','かけ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'パスタをゆでる','パスタをゆでる。（調味料: しょうゆ大さじ1、バター10g、塩こしょう少々、刻みのり適量）',null), (2,'にんにくとキャベツを炒める','にんにくとキャベツを炒める。',null), (3,'ツナとパスタ','ツナとパスタ、ゆで汁を加える。',null), (4,'しょうゆとバターで味付けし','しょうゆとバターで味付けし、刻みのりをのせる。','ゆで汁を少し入れると味がなじむ。')) as v(step_number, title, description, tips);

-- 54. トマトとベーコンのパスタ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'トマトとベーコンのパスタ', 'トマトは煮詰めると甘みとコクが出る。', 20, 1, 'western', 'master', 'とまととべーこんのぱすた', 'pasta', 'easy'
  where not exists (select 1 from recipes where name = 'トマトとベーコンのパスタ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('パスタ','g',80::numeric,null), ('トマト缶','缶',0.5::numeric,null), ('ベーコン','g',40::numeric,null), ('玉ねぎ','個',0.25::numeric,null), ('にんにく','かけ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'パスタをゆでる','パスタをゆでる。（調味料: オリーブ油大さじ1、塩小さじ1/3、砂糖小さじ1、黒こしょう少々、粉チーズ適量）',null), (2,'にんにく','にんにく、ベーコン、玉ねぎを炒める。',null), (3,'トマト缶を加えて8分煮る','トマト缶を加えて8分煮る。',null), (4,'パスタを和えて粉チーズを振る','パスタを和えて粉チーズを振る。','トマトは煮詰めると甘みとコクが出る。')) as v(step_number, title, description, tips);

-- 55. ほうれん草とツナのクリームパスタ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ほうれん草とツナのクリームパスタ', '牛乳は少しずつ加えるとダマになりにくい。', 20, 1, 'western', 'master', 'ほうれんそうとつなのくりーむぱすた', 'pasta', 'easy'
  where not exists (select 1 from recipes where name = 'ほうれん草とツナのクリームパスタ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('パスタ','g',80::numeric,null), ('ほうれん草','株',2::numeric,null), ('ツナ缶','缶',1::numeric,null), ('玉ねぎ','個',0.25::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'パスタをゆでる','パスタをゆでる。（調味料: 牛乳150ml、小麦粉大さじ1、バター10g、コンソメ小さじ1、塩こしょう少々）',null), (2,'バターで玉ねぎとほうれん草を','バターで玉ねぎとほうれん草を炒める。',null), (3,'小麦粉を振り','小麦粉を振り、牛乳を少しずつ加える。',null), (4,'ツナとパスタを和えて味を整え','ツナとパスタを和えて味を整える。','牛乳は少しずつ加えるとダマになりにくい。')) as v(step_number, title, description, tips);

-- 56. 鮭とほうれん草のクリームパスタ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鮭とほうれん草のクリームパスタ', '鮭の塩気があるので塩は控えめに。', 20, 1, 'western', 'master', 'さけとほうれんそうのくりーむぱすた', 'pasta', 'easy'
  where not exists (select 1 from recipes where name = '鮭とほうれん草のクリームパスタ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('パスタ','g',80::numeric,null), ('鮭','切れ',1::numeric,null), ('ほうれん草','株',2::numeric,null), ('玉ねぎ','個',0.25::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'パスタをゆで','パスタをゆで、鮭を焼いてほぐす。（調味料: 牛乳150ml、小麦粉大さじ1、バター10g、コンソメ小さじ1、塩こしょう少々）',null), (2,'バターで玉ねぎとほうれん草を','バターで玉ねぎとほうれん草を炒める。',null), (3,'小麦粉と牛乳でクリームソース','小麦粉と牛乳でクリームソースを作る。',null), (4,'鮭とパスタを和える','鮭とパスタを和える。','鮭の塩気があるので塩は控えめに。')) as v(step_number, title, description, tips);

-- 57. 納豆パスタ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '納豆パスタ', 'バターでコクが増して納豆とよく合う。', 15, 1, 'western', 'master', 'なっとうぱすた', 'pasta', 'easy'
  where not exists (select 1 from recipes where name = '納豆パスタ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('パスタ','g',80::numeric,null), ('納豆','パック',1::numeric,null), ('長ねぎ','cm',5::numeric,null), ('青じそ','枚',2::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'パスタをゆでる','パスタをゆでる。（調味料: めんつゆ大さじ2、バター10g、刻みのり適量）',null), (2,'納豆を付属のタレと混ぜる','納豆を付属のタレと混ぜる。',null), (3,'パスタにバターとめんつゆを絡','パスタにバターとめんつゆを絡める。',null), (4,'納豆','納豆、大葉、長ねぎ、刻みのりをのせる。','バターでコクが増して納豆とよく合う。')) as v(step_number, title, description, tips);

-- 58. 白菜とベーコンのクリームパスタ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '白菜とベーコンのクリームパスタ', '白菜が余ったときの消費に最適。', 20, 1, 'western', 'master', 'はくさいとべーこんのくりーむぱすた', 'pasta', 'easy'
  where not exists (select 1 from recipes where name = '白菜とベーコンのクリームパスタ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('パスタ','g',80::numeric,null), ('白菜','g',200::numeric,null), ('ベーコン','g',40::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'パスタをゆでる','パスタをゆでる。（調味料: 牛乳150ml、小麦粉大さじ1、バター10g、コンソメ小さじ1、黒こしょう少々）',null), (2,'バターでベーコンと白菜を炒め','バターでベーコンと白菜を炒める。',null), (3,'小麦粉を振り','小麦粉を振り、牛乳を加えてとろみをつける。',null), (4,'パスタを和えて黒こしょうを振','パスタを和えて黒こしょうを振る。','白菜が余ったときの消費に最適。')) as v(step_number, title, description, tips);

-- 59. 鶏むね肉と長ねぎの塩パスタ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鶏むね肉と長ねぎの塩パスタ', 'ゆで汁で乳化させると塩味が全体に回る。', 20, 1, 'western', 'master', 'とりむねにくとながねぎのしおぱすた', 'pasta', 'easy'
  where not exists (select 1 from recipes where name = '鶏むね肉と長ねぎの塩パスタ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('パスタ','g',80::numeric,null), ('鶏むね肉','g',80::numeric,null), ('長ねぎ','本',0.5::numeric,null), ('にんにく','かけ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'パスタをゆでる','パスタをゆでる。（調味料: オリーブ油大さじ1、酒大さじ1、塩小さじ1/3、レモン汁小さじ1、黒こしょう少々）',null), (2,'鶏むね肉を薄切りにして焼く','鶏むね肉を薄切りにして焼く。',null), (3,'長ねぎとにんにくを加えて炒め','長ねぎとにんにくを加えて炒める。',null), (4,'パスタとゆで汁を和え','パスタとゆで汁を和え、レモン汁で仕上げる。','ゆで汁で乳化させると塩味が全体に回る。')) as v(step_number, title, description, tips);

-- 60. さば缶トマトパスタ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'さば缶トマトパスタ', 'さば缶の汁にもうま味があるので捨てない。', 20, 1, 'western', 'master', 'さばかんとまとぱすた', 'pasta', 'easy'
  where not exists (select 1 from recipes where name = 'さば缶トマトパスタ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('パスタ','g',80::numeric,null), ('さば缶','缶',1::numeric,null), ('トマト缶','缶',0.5::numeric,null), ('玉ねぎ','個',0.25::numeric,null), ('にんにく','かけ',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'パスタをゆでる','パスタをゆでる。（調味料: オリーブ油大さじ1、塩小さじ1/3、砂糖小さじ1、黒こしょう少々）',null), (2,'にんにくと玉ねぎを炒める','にんにくと玉ねぎを炒める。',null), (3,'トマト缶とさば缶を汁ごと加え','トマト缶とさば缶を汁ごと加えて煮る。',null), (4,'パスタを和える','パスタを和える。','さば缶の汁にもうま味があるので捨てない。')) as v(step_number, title, description, tips);

-- 61. 鶏むね肉のピカタ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鶏むね肉のピカタ', '卵衣で鶏むね肉がしっとり仕上がる。', 20, 1, 'western', 'master', 'とりむねにくのぴかた', 'main', 'easy'
  where not exists (select 1 from recipes where name = '鶏むね肉のピカタ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('鶏むね肉','g',150::numeric,null), ('卵','個',1::numeric,null), ('キャベツ','g',100::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'鶏むね肉をそぎ切りにして塩こ','鶏むね肉をそぎ切りにして塩こしょうと小麦粉をまぶす。（調味料: 小麦粉大さじ1、粉チーズ大さじ1、塩こしょう少々、オリーブ油大さじ1、ケチャップ適量）',null), (2,'卵と粉チーズを混ぜた衣にくぐ','卵と粉チーズを混ぜた衣にくぐらせる。',null), (3,'フライパンで両面を焼く','フライパンで両面を焼く。',null), (4,'千切りキャベツとケチャップを','千切りキャベツとケチャップを添える。','卵衣で鶏むね肉がしっとり仕上がる。')) as v(step_number, title, description, tips);

-- 62. 豚こま肉のトマト煮
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '豚こま肉のトマト煮', 'パンにもご飯にも合う。', 25, 1, 'western', 'master', 'ぶたこまにくのとまとに', 'main', 'easy'
  where not exists (select 1 from recipes where name = '豚こま肉のトマト煮')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('豚こま切れ肉','g',120::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('しめじ','g',50::numeric,null), ('トマト缶','缶',0.5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'豚こま肉と玉ねぎを炒める','豚こま肉と玉ねぎを炒める。（調味料: にんにくチューブ1cm、オリーブ油大さじ1、コンソメ小さじ1、砂糖小さじ1、塩こしょう少々）',null), (2,'しめじとトマト缶を加える','しめじとトマト缶を加える。',null), (3,'蓋をして12分煮る','蓋をして12分煮る。',null), (4,'塩こしょうで味を整える','塩こしょうで味を整える。','パンにもご飯にも合う。')) as v(step_number, title, description, tips);

-- 63. ミートボールのトマト煮
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ミートボールのトマト煮', '丸める前に手を水で濡らすとくっつきにくい。', 25, 1, 'western', 'master', 'みーとぼーるのとまとに', 'main', 'easy'
  where not exists (select 1 from recipes where name = 'ミートボールのトマト煮')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('合いびき肉','g',120::numeric,null), ('玉ねぎ','個',0.25::numeric,null), ('トマト缶','缶',0.5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'ひき肉に玉ねぎ','ひき肉に玉ねぎ、パン粉、牛乳、塩こしょうを混ぜて丸める。（調味料: パン粉大さじ2、牛乳大さじ1、塩こしょう少々、コンソメ小さじ1、砂糖小さじ1、オリーブ油大さじ1）',null), (2,'フライパンで焼き色をつける','フライパンで焼き色をつける。',null), (3,'トマト缶と調味料を加えて12','トマト缶と調味料を加えて12分煮る。',null), (4,'器に盛る','器に盛る。','丸める前に手を水で濡らすとくっつきにくい。')) as v(step_number, title, description, tips);

-- 64. 鶏肉のトマト煮込み
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鶏肉のトマト煮込み', 'なすがトマトのうま味を吸っておいしい。', 25, 1, 'western', 'master', 'とりにくのとまとにこみ', 'main', 'easy'
  where not exists (select 1 from recipes where name = '鶏肉のトマト煮込み')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('鶏もも肉','g',150::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('なす','本',1::numeric,null), ('トマト缶','缶',0.5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'鶏もも肉を焼いて取り出す','鶏もも肉を焼いて取り出す。（調味料: にんにくチューブ1cm、オリーブ油大さじ1、コンソメ小さじ1、塩こしょう少々）',null), (2,'玉ねぎとなすを炒める','玉ねぎとなすを炒める。',null), (3,'トマト缶と鶏肉を戻して15分','トマト缶と鶏肉を戻して15分煮る。',null), (4,'塩こしょうで整える','塩こしょうで整える。','なすがトマトのうま味を吸っておいしい。')) as v(step_number, title, description, tips);

-- 65. じゃがいものガレット
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'じゃがいものガレット', 'じゃがいもは水にさらさないとまとまりやすい。', 20, 1, 'western', 'master', 'じゃがいものがれっと', 'main', 'easy'
  where not exists (select 1 from recipes where name = 'じゃがいものガレット')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('じゃがいも','個',2::numeric,null), ('ベーコン','g',30::numeric,null), ('ピザ用チーズ','g',30::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'じゃがいもを細切りにする','じゃがいもを細切りにする。（調味料: 塩小さじ1/3、黒こしょう少々、オリーブ油大さじ1）',null), (2,'ベーコンとチーズ','ベーコンとチーズ、塩こしょうを混ぜる。',null), (3,'フライパンに広げて押し付けな','フライパンに広げて押し付けながら焼く。',null), (4,'両面カリッと焼く','両面カリッと焼く。','じゃがいもは水にさらさないとまとまりやすい。')) as v(step_number, title, description, tips);

-- 66. 鮭のムニエル レモンバター
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鮭のムニエル レモンバター', '小麦粉の衣で身がふっくらする。', 20, 1, 'western', 'master', 'さけのむにえるれもんばたー', 'main', 'easy'
  where not exists (select 1 from recipes where name = '鮭のムニエル レモンバター')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('鮭','切れ',1::numeric,null), ('ブロッコリー','g',50::numeric,null), ('レモン','個',0.25::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'鮭に塩こしょうと小麦粉をまぶ','鮭に塩こしょうと小麦粉をまぶす。（調味料: 小麦粉大さじ1、バター10g、塩こしょう少々、しょうゆ小さじ1）',null), (2,'フライパンで両面を焼く','フライパンで両面を焼く。',null), (3,'バターとしょうゆ','バターとしょうゆ、レモン汁を絡める。',null), (4,'ゆでたブロッコリーを添える','ゆでたブロッコリーを添える。','小麦粉の衣で身がふっくらする。')) as v(step_number, title, description, tips);

-- 67. じゃがいもグラタン
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'じゃがいもグラタン', 'じゃがいもを先に加熱すると焼き時間が短い。', 30, 1, 'western', 'master', 'じゃがいもぐらたん', 'main', 'easy'
  where not exists (select 1 from recipes where name = 'じゃがいもグラタン')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('じゃがいも','個',2::numeric,null), ('玉ねぎ','個',0.25::numeric,null), ('ベーコン','g',40::numeric,null), ('ピザ用チーズ','g',50::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'じゃがいもを薄切りにして電子','じゃがいもを薄切りにして電子レンジで5分加熱する。（調味料: 牛乳200ml、小麦粉大さじ1、バター10g、コンソメ小さじ1、塩こしょう少々）',null), (2,'バターで玉ねぎとベーコンを炒','バターで玉ねぎとベーコンを炒め、小麦粉と牛乳でソースを作る。',null), (3,'耐熱皿にじゃがいもとソース','耐熱皿にじゃがいもとソース、チーズを重ねる。',null), (4,'トースターで10分焼く','トースターで10分焼く。','じゃがいもを先に加熱すると焼き時間が短い。')) as v(step_number, title, description, tips);

-- 68. ポークチャップ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ポークチャップ', 'ケチャップは少し炒めると酸味がまろやかになる。', 20, 1, 'western', 'master', 'ぽーくちゃっぷ', 'main', 'easy'
  where not exists (select 1 from recipes where name = 'ポークチャップ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('豚ロース','g',120::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('ピーマン','個',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'豚肉に塩こしょうと小麦粉をま','豚肉に塩こしょうと小麦粉をまぶして焼く。（調味料: ケチャップ大さじ3、ウスターソース大さじ1、砂糖小さじ1、小麦粉大さじ1、塩こしょう少々、サラダ油小さじ2）',null), (2,'玉ねぎとピーマンを加えて炒め','玉ねぎとピーマンを加えて炒める。',null), (3,'ケチャップなどの調味料を絡め','ケチャップなどの調味料を絡める。',null), (4,'器に盛る','器に盛る。','ケチャップは少し炒めると酸味がまろやかになる。')) as v(step_number, title, description, tips);

-- 69. 鶏むね肉のチーズ焼き
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鶏むね肉のチーズ焼き', '蓋をするとチーズが早く溶ける。', 20, 1, 'western', 'master', 'とりむねにくのちーずやき', 'main', 'easy'
  where not exists (select 1 from recipes where name = '鶏むね肉のチーズ焼き')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('鶏むね肉','g',150::numeric,null), ('トマト','個',0.5::numeric,null), ('ピザ用チーズ','g',40::numeric,null), ('玉ねぎ','個',0.25::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'鶏むね肉をそぎ切りにして焼く','鶏むね肉をそぎ切りにして焼く。（調味料: 塩こしょう少々、オリーブ油大さじ1、ケチャップ大さじ1）',null), (2,'玉ねぎを炒めて鶏肉にのせる','玉ねぎを炒めて鶏肉にのせる。',null), (3,'ケチャップ','ケチャップ、トマト、チーズをのせる。',null), (4,'蓋をしてチーズが溶けるまで蒸','蓋をしてチーズが溶けるまで蒸し焼きにする。','蓋をするとチーズが早く溶ける。')) as v(step_number, title, description, tips);

-- 70. ラタトゥイユ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ラタトゥイユ', '冷やしてもおいしく、作り置き向き。', 30, 1, 'western', 'master', 'らたとぅいゆ', 'main', 'easy'
  where not exists (select 1 from recipes where name = 'ラタトゥイユ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('なす','本',1::numeric,null), ('ズッキーニ','本',0.5::numeric,null), ('玉ねぎ','個',0.5::numeric,null), ('ピーマン','個',1::numeric,null), ('トマト缶','缶',0.5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'野菜を一口大に切る','野菜を一口大に切る。（調味料: にんにく1かけ、オリーブ油大さじ2、塩小さじ1/2、砂糖小さじ1、黒こしょう少々）',null), (2,'オリーブ油でにんにくと玉ねぎ','オリーブ油でにんにくと玉ねぎを炒める。',null), (3,'残りの野菜とトマト缶を加える','残りの野菜とトマト缶を加える。',null), (4,'蓋をして15分煮て味を整える','蓋をして15分煮て味を整える。','冷やしてもおいしく、作り置き向き。')) as v(step_number, title, description, tips);

-- 71. 麻婆なす
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '麻婆なす', 'なすを先に加熱すると油の吸収が減る。', 20, 1, 'chinese', 'master', 'まーぼーなす', 'main', 'easy'
  where not exists (select 1 from recipes where name = '麻婆なす')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('なす','本',2::numeric,null), ('豚ひき肉','g',80::numeric,null), ('長ねぎ','cm',10::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'なすを乱切りにして電子レンジ','なすを乱切りにして電子レンジで3分加熱する。（調味料: 豆板醤小さじ1、甜麺醤大さじ1、しょうゆ小さじ2、酒大さじ1、水100ml、片栗粉小さじ2、ごま油小さじ2）',null), (2,'豚ひき肉と長ねぎを炒める','豚ひき肉と長ねぎを炒める。',null), (3,'なすと調味料','なすと調味料、水を加えて煮る。',null), (4,'とろみをつける','とろみをつける。','なすを先に加熱すると油の吸収が減る。')) as v(step_number, title, description, tips);

-- 72. 八宝菜風白菜炒め
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '八宝菜風白菜炒め', '白菜の芯から炒めると火の通りがそろう。', 20, 1, 'chinese', 'master', 'はっぽうさいふうはくさいいため', 'main', 'easy'
  where not exists (select 1 from recipes where name = '八宝菜風白菜炒め')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('白菜','g',200::numeric,null), ('豚こま切れ肉','g',80::numeric,null), ('にんじん','本',0.25::numeric,null), ('しいたけ','枚',2::numeric,null), ('うずら卵','個',2::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'豚こま肉を炒める','豚こま肉を炒める。（調味料: 水150ml、鶏がらスープの素小さじ2、しょうゆ大さじ1、オイスターソース小さじ2、片栗粉大さじ1、ごま油小さじ2）',null), (2,'野菜を加えて炒める','野菜を加えて炒める。',null), (3,'水と調味料','水と調味料、うずら卵を加えて煮る。',null), (4,'とろみをつける','とろみをつける。','白菜の芯から炒めると火の通りがそろう。')) as v(step_number, title, description, tips);

-- 73. 鶏むね肉の中華炒め
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鶏むね肉の中華炒め', '片栗粉の衣で鶏むね肉がやわらかく仕上がる。', 15, 1, 'chinese', 'master', 'とりむねにくのちゅうかいため', 'main', 'easy'
  where not exists (select 1 from recipes where name = '鶏むね肉の中華炒め')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('鶏むね肉','g',120::numeric,null), ('ピーマン','個',2::numeric,null), ('玉ねぎ','個',0.25::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'鶏むね肉を細切りにして片栗粉','鶏むね肉を細切りにして片栗粉をまぶす。（調味料: しょうゆ大さじ1、オイスターソース大さじ1、酒大さじ1、砂糖小さじ1、片栗粉大さじ1、ごま油小さじ2）',null), (2,'フライパンで焼く','フライパンで焼く。',null), (3,'ピーマンと玉ねぎを加えて炒め','ピーマンと玉ねぎを加えて炒める。',null), (4,'調味料を絡める','調味料を絡める。','片栗粉の衣で鶏むね肉がやわらかく仕上がる。')) as v(step_number, title, description, tips);

-- 74. もやしと豚こま肉の中華炒め
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'もやしと豚こま肉の中華炒め', 'もやしは強火で短時間だとシャキッとする。', 15, 1, 'chinese', 'master', 'もやしとぶたこまにくのちゅうかいため', 'main', 'easy'
  where not exists (select 1 from recipes where name = 'もやしと豚こま肉の中華炒め')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('もやし','g',200::numeric,null), ('豚こま切れ肉','g',100::numeric,null), ('ニラ','束',0.5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'豚こま肉を炒める','豚こま肉を炒める。（調味料: しょうゆ大さじ1、オイスターソース小さじ2、酒大さじ1、鶏がらスープの素小さじ1、ごま油小さじ2、黒こしょう少々）',null), (2,'もやしを加えて強火で炒める','もやしを加えて強火で炒める。',null), (3,'ニラと調味料を加える','ニラと調味料を加える。',null), (4,'さっと炒めて仕上げる','さっと炒めて仕上げる。','もやしは強火で短時間だとシャキッとする。')) as v(step_number, title, description, tips);

-- 75. 豆腐と卵の中華あん
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '豆腐と卵の中華あん', '卵はとろみをつけた後に入れるとふんわりする。', 15, 1, 'chinese', 'master', 'とうふとたまごのちゅうかあん', 'main', 'easy'
  where not exists (select 1 from recipes where name = '豆腐と卵の中華あん')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('絹豆腐','丁',0.5::numeric,null), ('卵','個',2::numeric,null), ('長ねぎ','cm',5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'鍋に水と調味料を沸かす','鍋に水と調味料を沸かす。（調味料: 水150ml、鶏がらスープの素小さじ2、しょうゆ小さじ2、片栗粉小さじ2、ごま油小さじ1）',null), (2,'豆腐を入れて温める','豆腐を入れて温める。',null), (3,'とろみをつけて溶き卵を回し入','とろみをつけて溶き卵を回し入れる。',null), (4,'長ねぎとごま油を加える','長ねぎとごま油を加える。','卵はとろみをつけた後に入れるとふんわりする。')) as v(step_number, title, description, tips);

-- 76. 春巻き
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '春巻き', '具材を冷ましてから包むと皮が破れにくい。', 30, 1, 'chinese', 'master', 'はるまき', 'main', 'easy'
  where not exists (select 1 from recipes where name = '春巻き')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('春巻きの皮','枚',4::numeric,null), ('豚こま切れ肉','g',60::numeric,null), ('キャベツ','g',100::numeric,null), ('にんじん','本',0.25::numeric,null), ('春雨','g',20::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'春雨を戻し','春雨を戻し、具材を細切りにして炒める。（調味料: しょうゆ大さじ1、オイスターソース小さじ2、酒大さじ1、砂糖小さじ1、片栗粉小さじ2、水大さじ1、サラダ油適量）',null), (2,'調味料で味付けし','調味料で味付けし、水溶き片栗粉でまとめて冷ます。',null), (3,'皮で包む','皮で包む。',null), (4,'フライパンで揚げ焼きする','フライパンで揚げ焼きする。','具材を冷ましてから包むと皮が破れにくい。')) as v(step_number, title, description, tips);

-- 77. 小松菜と卵の中華炒め
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '小松菜と卵の中華炒め', '卵を先に炒めるとふんわり仕上がる。', 10, 1, 'chinese', 'master', 'こまつなとたまごのちゅうかいため', 'main', 'easy'
  where not exists (select 1 from recipes where name = '小松菜と卵の中華炒め')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('小松菜','株',2::numeric,null), ('卵','個',2::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'卵を炒めて半熟で取り出す','卵を炒めて半熟で取り出す。（調味料: 鶏がらスープの素小さじ1、塩こしょう少々、ごま油小さじ2）',null), (2,'小松菜をごま油で炒める','小松菜をごま油で炒める。',null), (3,'卵を戻して調味料で味付けする','卵を戻して調味料で味付けする。',null), (4,'さっと混ぜて仕上げる','さっと混ぜて仕上げる。','卵を先に炒めるとふんわり仕上がる。')) as v(step_number, title, description, tips);

-- 78. 白菜と春雨の中華煮
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '白菜と春雨の中華煮', '春雨がうま味を吸って主食代わりにもなる。', 20, 1, 'chinese', 'master', 'はくさいとはるさめのちゅうかに', 'main', 'easy'
  where not exists (select 1 from recipes where name = '白菜と春雨の中華煮')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('白菜','g',200::numeric,null), ('春雨','g',40::numeric,null), ('豚こま切れ肉','g',80::numeric,null), ('しいたけ','枚',2::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'豚こま肉を炒める','豚こま肉を炒める。（調味料: 水250ml、鶏がらスープの素小さじ2、しょうゆ大さじ1、オイスターソース小さじ2、ごま油小さじ1）',null), (2,'白菜としいたけ','白菜としいたけ、水、調味料を加えて煮る。',null), (3,'春雨を加えて4分煮る','春雨を加えて4分煮る。',null), (4,'ごま油を回しかける','ごま油を回しかける。','春雨がうま味を吸って主食代わりにもなる。')) as v(step_number, title, description, tips);

-- 79. キムチチゲ風スープ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'キムチチゲ風スープ', 'キムチを炒めると酸味がまろやかになる。', 20, 1, 'korean', 'master', 'きむちちげふうすーぷ', 'soup', 'easy'
  where not exists (select 1 from recipes where name = 'キムチチゲ風スープ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('キムチ','g',100::numeric,null), ('豚こま切れ肉','g',80::numeric,null), ('木綿豆腐','丁',0.5::numeric,null), ('長ねぎ','cm',10::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'ごま油でキムチと豚こま肉を炒','ごま油でキムチと豚こま肉を炒める。（調味料: 水400ml、鶏がらスープの素小さじ2、味噌大さじ1、しょうゆ小さじ1、ごま油小さじ1）',null), (2,'水と鶏がらスープの素を加えて','水と鶏がらスープの素を加えて煮る。',null), (3,'豆腐を入れて5分煮る','豆腐を入れて5分煮る。',null), (4,'味噌としょうゆで味を整え','味噌としょうゆで味を整え、長ねぎを散らす。','キムチを炒めると酸味がまろやかになる。')) as v(step_number, title, description, tips);

-- 80. チーズタッカルビ風
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'チーズタッカルビ風', '辛さはコチュジャンの量で調整できる。', 25, 1, 'korean', 'master', 'ちーずたっかるびふう', 'main', 'easy'
  where not exists (select 1 from recipes where name = 'チーズタッカルビ風')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('鶏もも肉','g',150::numeric,null), ('キャベツ','g',150::numeric,null), ('玉ねぎ','個',0.25::numeric,null), ('ピザ用チーズ','g',50::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'鶏もも肉を調味料にもみ込む','鶏もも肉を調味料にもみ込む。（調味料: コチュジャン大さじ1.5、しょうゆ大さじ1、砂糖大さじ1、酒大さじ1、にんにくチューブ1cm、ごま油小さじ2）',null), (2,'フライパンで鶏肉と野菜を炒め','フライパンで鶏肉と野菜を炒める。',null), (3,'蓋をして8分蒸し焼きにする','蓋をして8分蒸し焼きにする。',null), (4,'チーズをのせて溶かす','チーズをのせて溶かす。','辛さはコチュジャンの量で調整できる。')) as v(step_number, title, description, tips);

-- 81. 鶏むね肉のヤンニョム風
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '鶏むね肉のヤンニョム風', 'タレは火を弱めて絡めると焦げにくい。', 20, 1, 'korean', 'master', 'とりむねにくのやんにょむふう', 'main', 'easy'
  where not exists (select 1 from recipes where name = '鶏むね肉のヤンニョム風')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('鶏むね肉','g',150::numeric,null), ('白ごま',null,null::numeric,'適量'), ('小ねぎ',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'鶏むね肉を一口大に切り','鶏むね肉を一口大に切り、片栗粉をまぶす。（調味料: コチュジャン大さじ1、ケチャップ大さじ1、砂糖大さじ1、しょうゆ小さじ2、にんにくチューブ1cm、片栗粉大さじ2、サラダ油大さじ2）',null), (2,'フライパンで揚げ焼きする','フライパンで揚げ焼きする。',null), (3,'調味料を混ぜて絡める','調味料を混ぜて絡める。',null), (4,'白ごまと青ねぎを散らす','白ごまと青ねぎを散らす。','タレは火を弱めて絡めると焦げにくい。')) as v(step_number, title, description, tips);

-- 82. 豆腐チゲ風
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '豆腐チゲ風', '卵を半熟にすると辛さがまろやかになる。', 20, 1, 'korean', 'master', 'とうふちげふう', 'soup', 'easy'
  where not exists (select 1 from recipes where name = '豆腐チゲ風')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('絹豆腐','丁',0.5::numeric,null), ('豚こま切れ肉','g',60::numeric,null), ('キムチ','g',50::numeric,null), ('長ねぎ','cm',10::numeric,null), ('卵','個',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'ごま油で豚こま肉とキムチを炒','ごま油で豚こま肉とキムチを炒める。（調味料: 水350ml、鶏がらスープの素小さじ2、コチュジャン小さじ2、味噌小さじ2、ごま油小さじ1）',null), (2,'水と調味料を加えて煮る','水と調味料を加えて煮る。',null), (3,'豆腐を入れて5分煮る','豆腐を入れて5分煮る。',null), (4,'卵を落として長ねぎを散らす','卵を落として長ねぎを散らす。','卵を半熟にすると辛さがまろやかになる。')) as v(step_number, title, description, tips);

-- 83. チャプチェ風春雨炒め
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'チャプチェ風春雨炒め', '春雨は短く切ると食べやすい。', 20, 1, 'korean', 'master', 'ちゃぷちぇふうはるさめいため', 'main', 'easy'
  where not exists (select 1 from recipes where name = 'チャプチェ風春雨炒め')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('春雨','g',50::numeric,null), ('豚こま切れ肉','g',80::numeric,null), ('にんじん','本',0.25::numeric,null), ('ピーマン','個',1::numeric,null), ('玉ねぎ','個',0.25::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'春雨をゆでて水洗いする','春雨をゆでて水洗いする。（調味料: しょうゆ大さじ2、砂糖大さじ1、ごま油大さじ1、にんにくチューブ1cm、白ごま適量）',null), (2,'豚こま肉と野菜を炒める','豚こま肉と野菜を炒める。',null), (3,'春雨と調味料を加えて炒める','春雨と調味料を加えて炒める。',null), (4,'白ごまを振る','白ごまを振る。','春雨は短く切ると食べやすい。')) as v(step_number, title, description, tips);

-- 84. トムヤム風スープ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'トムヤム風スープ', 'レモン汁は最後に入れると香りが残る。', 20, 1, 'ethnic', 'master', 'とむやむふうすーぷ', 'main', 'easy'
  where not exists (select 1 from recipes where name = 'トムヤム風スープ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('えび','g',80::numeric,null), ('しめじ','g',50::numeric,null), ('トマト','個',0.5::numeric,null), ('玉ねぎ','個',0.25::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'水と鶏がらスープの素を沸かす','水と鶏がらスープの素を沸かす。（調味料: 水400ml、鶏がらスープの素小さじ2、ナンプラー大さじ1、レモン汁大さじ1、砂糖小さじ1、豆板醤小さじ1/2）',null), (2,'玉ねぎとしめじ','玉ねぎとしめじ、トマトを煮る。',null), (3,'えびを加えて火を通す','えびを加えて火を通す。',null), (4,'調味料で味を整える','調味料で味を整える。','レモン汁は最後に入れると香りが残る。')) as v(step_number, title, description, tips);

-- 85. グリーンカレー風
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'グリーンカレー風', 'ペーストの量で辛さを調整できる。', 25, 1, 'ethnic', 'master', 'ぐりーんかれーふう', 'main', 'easy'
  where not exists (select 1 from recipes where name = 'グリーンカレー風')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('鶏もも肉','g',120::numeric,null), ('なす','本',1::numeric,null), ('ピーマン','個',1::numeric,null), ('玉ねぎ','個',0.25::numeric,null), ('米','膳',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'鶏もも肉と野菜を炒める','鶏もも肉と野菜を炒める。（調味料: ココナッツミルク200ml、水100ml、グリーンカレーペースト大さじ1、ナンプラー小さじ2、砂糖小さじ1）',null), (2,'グリーンカレーペーストを加え','グリーンカレーペーストを加えて炒める。',null), (3,'ココナッツミルクと水を加えて','ココナッツミルクと水を加えて12分煮る。',null), (4,'ナンプラーと砂糖で味を整え','ナンプラーと砂糖で味を整え、ご飯にかける。','ペーストの量で辛さを調整できる。')) as v(step_number, title, description, tips);

-- 86. パッタイ風焼きそば
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'パッタイ風焼きそば', '甘酸っぱい味付けが特徴。', 20, 1, 'ethnic', 'master', 'ぱったいふうやきそば', 'main', 'easy'
  where not exists (select 1 from recipes where name = 'パッタイ風焼きそば')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('焼きそば麺','玉',1::numeric,null), ('えび','g',60::numeric,null), ('もやし','g',100::numeric,null), ('ニラ','束',0.5::numeric,null), ('卵','個',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'えびともやし','えびともやし、ニラを炒める。（調味料: ナンプラー大さじ1、砂糖大さじ1、酢大さじ1、ケチャップ大さじ1、ごま油小さじ2、ピーナッツ適量）',null), (2,'麺を加えてほぐす','麺を加えてほぐす。',null), (3,'調味料を絡める','調味料を絡める。',null), (4,'溶き卵を加えて炒め','溶き卵を加えて炒め、ピーナッツを散らす。','甘酸っぱい味付けが特徴。')) as v(step_number, title, description, tips);

-- 87. 白菜のコールスロー
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '白菜のコールスロー', '塩もみで白菜の甘みが引き立つ。', 15, 1, 'japanese', 'master', 'はくさいのこーるすろー', 'salad', 'easy'
  where not exists (select 1 from recipes where name = '白菜のコールスロー')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('白菜','g',200::numeric,null), ('にんじん','本',0.25::numeric,null), ('ツナ缶','缶',0.5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'白菜とにんじんを細切りにして','白菜とにんじんを細切りにして塩もみする。（調味料: マヨネーズ大さじ2、酢大さじ1、砂糖小さじ2、塩小さじ1/2、黒こしょう少々）',null), (2,'10分置いて水気を絞る','10分置いて水気を絞る。',null), (3,'ツナと調味料で和える','ツナと調味料で和える。',null), (4,'冷蔵庫で少し冷やす','冷蔵庫で少し冷やす。','塩もみで白菜の甘みが引き立つ。')) as v(step_number, title, description, tips);

-- 88. キャベツとツナのサラダ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'キャベツとツナのサラダ', '軽く加熱するとかさが減って食べやすい。', 10, 1, 'japanese', 'master', 'きゃべつとつなのさらだ', 'salad', 'easy'
  where not exists (select 1 from recipes where name = 'キャベツとツナのサラダ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('キャベツ','g',200::numeric,null), ('ツナ缶','缶',1::numeric,null), ('きゅうり','本',0.5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'キャベツときゅうりを細切りに','キャベツときゅうりを細切りにする。（調味料: マヨネーズ大さじ2、しょうゆ小さじ1、砂糖小さじ1、黒こしょう少々）',null), (2,'電子レンジで2分加熱して水気','電子レンジで2分加熱して水気を絞る。',null), (3,'ツナと調味料で和える','ツナと調味料で和える。',null), (4,'器に盛る','器に盛る。','軽く加熱するとかさが減って食べやすい。')) as v(step_number, title, description, tips);

-- 89. ブロッコリーと卵のサラダ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ブロッコリーと卵のサラダ', 'ゆで卵は半熟気味だと濃厚になる。', 15, 1, 'japanese', 'master', 'ぶろっこりーとたまごのさらだ', 'salad', 'easy'
  where not exists (select 1 from recipes where name = 'ブロッコリーと卵のサラダ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('ブロッコリー','g',100::numeric,null), ('卵','個',2::numeric,null), ('ベーコン','g',30::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'ブロッコリーをゆで','ブロッコリーをゆで、卵をゆで卵にする。（調味料: マヨネーズ大さじ2、粒マスタード小さじ1、塩こしょう少々）',null), (2,'ベーコンをカリッと焼く','ベーコンをカリッと焼く。',null), (3,'卵を粗く刻む','卵を粗く刻む。',null), (4,'調味料で和える','調味料で和える。','ゆで卵は半熟気味だと濃厚になる。')) as v(step_number, title, description, tips);

-- 90. トマトと玉ねぎのマリネ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'トマトと玉ねぎのマリネ', '玉ねぎをさらすと辛みが和らぐ。', 15, 1, 'japanese', 'master', 'とまととたまねぎのまりね', 'salad', 'easy'
  where not exists (select 1 from recipes where name = 'トマトと玉ねぎのマリネ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('トマト','個',1::numeric,null), ('玉ねぎ','個',0.25::numeric,null), ('青じそ','枚',2::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'トマトをくし形に切り','トマトをくし形に切り、玉ねぎを薄切りにする。（調味料: 酢大さじ2、オリーブ油大さじ1、砂糖小さじ2、塩小さじ1/3、黒こしょう少々）',null), (2,'玉ねぎを水にさらす','玉ねぎを水にさらす。',null), (3,'調味料を混ぜる','調味料を混ぜる。',null), (4,'トマトと玉ねぎを和えて10分','トマトと玉ねぎを和えて10分置く。','玉ねぎをさらすと辛みが和らぐ。')) as v(step_number, title, description, tips);

-- 91. きゅうりとわかめの酢の物
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'きゅうりとわかめの酢の物', '水気をしっかり絞ると味がぼやけない。', 15, 1, 'japanese', 'master', 'きゅうりとわかめのすのもの', 'salad', 'easy'
  where not exists (select 1 from recipes where name = 'きゅうりとわかめの酢の物')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('きゅうり','本',1::numeric,null), ('わかめ','大さじ',1::numeric,null), ('しらす','g',30::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'きゅうりを薄切りにして塩もみ','きゅうりを薄切りにして塩もみする。（調味料: 酢大さじ2、砂糖大さじ1、しょうゆ小さじ1、塩小さじ1/3、白ごま適量）',null), (2,'わかめを水で戻す','わかめを水で戻す。',null), (3,'水気を絞ったきゅうりとわかめ','水気を絞ったきゅうりとわかめ、しらすを調味料で和える。',null), (4,'白ごまを振る','白ごまを振る。','水気をしっかり絞ると味がぼやけない。')) as v(step_number, title, description, tips);

-- 92. 白菜の浅漬け
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '白菜の浅漬け', 'ポリ袋で作ると洗い物が少ない。', 20, 1, 'japanese', 'master', 'はくさいのあさづけ', 'salad', 'easy'
  where not exists (select 1 from recipes where name = '白菜の浅漬け')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('白菜','g',300::numeric,null), ('にんじん','本',0.25::numeric,null), ('昆布','cm',5::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'白菜とにんじんを切る','白菜とにんじんを切る。（調味料: 塩小さじ1、砂糖小さじ1、酢小さじ1、唐辛子少々）',null), (2,'塩と砂糖をもみ込む','塩と砂糖をもみ込む。',null), (3,'重しをして15分置く','重しをして15分置く。',null), (4,'水気を絞り','水気を絞り、酢と唐辛子を加える。','ポリ袋で作ると洗い物が少ない。')) as v(step_number, title, description, tips);

-- 93. 小松菜のナムル
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '小松菜のナムル', 'レンジ加熱で鍋いらず。', 10, 1, 'japanese', 'master', 'こまつなのなむる', 'salad', 'easy'
  where not exists (select 1 from recipes where name = '小松菜のナムル')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('小松菜','株',2::numeric,null), ('にんじん','本',0.25::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'小松菜とにんじんを切る','小松菜とにんじんを切る。（調味料: ごま油大さじ1、しょうゆ小さじ2、にんにくチューブ1cm、白ごま大さじ1、塩少々）',null), (2,'電子レンジで3分加熱する','電子レンジで3分加熱する。',null), (3,'水気を絞る','水気を絞る。',null), (4,'調味料で和える','調味料で和える。','レンジ加熱で鍋いらず。')) as v(step_number, title, description, tips);

-- 94. 卵とキャベツのホットサンド風トースト
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '卵とキャベツのホットサンド風トースト', '押さえながら焼くと具材がなじむ。', 15, 1, 'western', 'master', 'たまごときゃべつのほっとさんどふうとーすと', 'breakfast', 'easy'
  where not exists (select 1 from recipes where name = '卵とキャベツのホットサンド風トースト')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('食パン','枚',2::numeric,null), ('卵','個',2::numeric,null), ('キャベツ','g',100::numeric,null), ('スライスチーズ','枚',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'キャベツを千切りにして塩こし','キャベツを千切りにして塩こしょうで炒める。（調味料: マヨネーズ大さじ1、塩こしょう少々、バター5g）',null), (2,'卵を焼いて半熟にする','卵を焼いて半熟にする。',null), (3,'パンにマヨネーズを塗り','パンにマヨネーズを塗り、具材とチーズを挟む。',null), (4,'フライパンでバター焼きして押','フライパンでバター焼きして押さえる。','押さえながら焼くと具材がなじむ。')) as v(step_number, title, description, tips);

-- 95. 納豆トースト
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '納豆トースト', 'チーズが納豆のにおいをまろやかにする。', 10, 1, 'western', 'master', 'なっとうとーすと', 'breakfast', 'easy'
  where not exists (select 1 from recipes where name = '納豆トースト')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('食パン','枚',1::numeric,null), ('納豆','パック',1::numeric,null), ('スライスチーズ','枚',1::numeric,null), ('小ねぎ',null,null::numeric,'適量')) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'納豆をタレと混ぜる','納豆をタレと混ぜる。（調味料: マヨネーズ小さじ2、しょうゆ小さじ1/2）',null), (2,'パンにマヨネーズを塗る','パンにマヨネーズを塗る。',null), (3,'納豆とチーズをのせる','納豆とチーズをのせる。',null), (4,'トースターで焼き','トースターで焼き、青ねぎを散らす。','チーズが納豆のにおいをまろやかにする。')) as v(step_number, title, description, tips);

-- 96. ツナメルトトースト
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'ツナメルトトースト', '玉ねぎの食感がアクセントになる。', 10, 1, 'western', 'master', 'つなめるととーすと', 'breakfast', 'easy'
  where not exists (select 1 from recipes where name = 'ツナメルトトースト')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('食パン','枚',1::numeric,null), ('ツナ缶','缶',0.5::numeric,null), ('玉ねぎ','個',0.125::numeric,null), ('ピザ用チーズ','g',30::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'ツナとみじん切りの玉ねぎ','ツナとみじん切りの玉ねぎ、マヨネーズを混ぜる。（調味料: マヨネーズ大さじ1、黒こしょう少々）',null), (2,'パンにのせる','パンにのせる。',null), (3,'チーズをのせてトースターで焼','チーズをのせてトースターで焼く。',null), (4,'黒こしょうを振る','黒こしょうを振る。','玉ねぎの食感がアクセントになる。')) as v(step_number, title, description, tips);

-- 97. フレンチトースト
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'フレンチトースト', '前日に浸しておくと朝が楽。', 20, 1, 'western', 'master', 'ふれんちとーすと', 'breakfast', 'easy'
  where not exists (select 1 from recipes where name = 'フレンチトースト')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('食パン','枚',2::numeric,null), ('卵','個',1::numeric,null), ('牛乳','ml',100::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'卵','卵、牛乳、砂糖を混ぜる。（調味料: 砂糖大さじ1、バター10g、はちみつ適量）',null), (2,'パンを浸して10分置く','パンを浸して10分置く。',null), (3,'バターで両面を焼く','バターで両面を焼く。',null), (4,'はちみつをかける','はちみつをかける。','前日に浸しておくと朝が楽。')) as v(step_number, title, description, tips);

-- 98. おにぎらず（ツナマヨ）
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select 'おにぎらず（ツナマヨ）', 'ラップで包むと形が崩れにくい。', 15, 1, 'western', 'master', 'おにぎらずつなまよ', 'breakfast', 'easy'
  where not exists (select 1 from recipes where name = 'おにぎらず（ツナマヨ）')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('米','膳',1::numeric,null), ('海苔','枚',1::numeric,null), ('ツナ缶','缶',0.5::numeric,null), ('卵','個',1::numeric,null), ('レタス','枚',1::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'ツナとマヨネーズを混ぜ','ツナとマヨネーズを混ぜ、卵焼きを作る。（調味料: マヨネーズ大さじ1、しょうゆ小さじ1/2、塩少々）',null), (2,'ラップの上にのりを置き','ラップの上にのりを置き、ご飯を広げる。',null), (3,'具材をのせてご飯を重ねる','具材をのせてご飯を重ねる。',null), (4,'のりで包んで半分に切る','のりで包んで半分に切る。','ラップで包むと形が崩れにくい。')) as v(step_number, title, description, tips);

-- 99. 味噌焼きおにぎり
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '味噌焼きおにぎり', '味噌は焦げやすいので弱火で焼く。', 15, 1, 'western', 'master', 'みそやきおにぎり', 'breakfast', 'easy'
  where not exists (select 1 from recipes where name = '味噌焼きおにぎり')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('米','膳',1::numeric,null), ('白ごま',null,null::numeric,'適量'), ('青じそ','枚',2::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'ご飯をおにぎりに握る','ご飯をおにぎりに握る。（調味料: 味噌大さじ1、みりん小さじ2、砂糖小さじ1、ごま油小さじ1）',null), (2,'味噌','味噌、みりん、砂糖を混ぜる。',null), (3,'おにぎりの両面に塗る','おにぎりの両面に塗る。',null), (4,'フライパンでごま油焼きし','フライパンでごま油焼きし、白ごまと大葉を添える。','味噌は焦げやすいので弱火で焼く。')) as v(step_number, title, description, tips);

-- 100. 豆腐パンケーキ
with r as (
  insert into recipes (name, description, cook_time, servings, cuisine, scope, name_kana, category, difficulty)
  select '豆腐パンケーキ', '豆腐入りでもっちり、たんぱく質も摂れる。', 20, 1, 'western', 'master', 'とうふぱんけーき', 'breakfast', 'easy'
  where not exists (select 1 from recipes where name = '豆腐パンケーキ')
  returning id
), ing as (
  insert into recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
  select r.id, i.id, v.unit, v.amount, v.note
  from r
  cross join (values ('絹豆腐','g',100::numeric,null), ('ホットケーキミックス','g',100::numeric,null), ('卵','個',1::numeric,null), ('牛乳','大さじ',2::numeric,null)) as v(name, unit, amount, note)
  join lateral (select id from ingredients where name = v.name order by created_at limit 1) i on true
  returning 1
)
insert into recipe_steps (recipe_id, step_number, title, description, tips)
select r.id, v.step_number, v.title, v.description, v.tips
from r
cross join (values (1,'豆腐をなめらかになるまで混ぜ','豆腐をなめらかになるまで混ぜる。（調味料: サラダ油小さじ1、はちみつ適量、バター5g）',null), (2,'ホットケーキミックス','ホットケーキミックス、卵、牛乳を加えて混ぜる。',null), (3,'フライパンで両面を焼く','フライパンで両面を焼く。',null), (4,'バターとはちみつをのせる','バターとはちみつをのせる。','豆腐入りでもっちり、たんぱく質も摂れる。')) as v(step_number, title, description, tips);

commit;
