-- 食材単位基盤（2026-12-30）
-- ingredients に単位換算用の標準量と保存場所を設定する。冪等・追加のみ。再実行可能。
--
-- 換算経路: sub_unit →(sub_unit_amount) unit →(standard_amount) base_unit
--   例 卵:   unit=個, sub_unit=パック, sub_unit_amount=10（1パック=10個）,
--            base_unit=g, standard_amount=80（1個=約80g）
--   例 牛乳: unit=パック, base_unit=ml, standard_amount=1000（1パック=1000ml）
--   例 豆腐: unit=丁, base_unit=g, standard_amount=300（1丁=300g）
-- standard_amount は「約」の標準値（個体差あり）。表示・在庫は unit（メイン単位）で持ち、
-- レシピ分量と単位が違う場合だけ base_unit に換算して消費計算する。

alter table public.ingredients
  add column if not exists base_unit text,          -- 'g' | 'ml' | '個'
  add column if not exists standard_amount numeric, -- unit 1つあたりの base_unit 量
  add column if not exists sub_unit text,           -- 買い物単位（卵のパック等）
  add column if not exists sub_unit_amount numeric; -- sub_unit 1つあたりの unit 量

-- 1) 名前ベースのマッピングで master 食材を一括設定
--    category / unit / base_unit / standard_amount はマッピング値で統一する。
--    storage_type は既存値があれば尊重し、NULL のときだけ埋める。
with m(name, category, unit, base_unit, standard_amount, sub_unit, sub_unit_amount, storage_type) as (
  values
    ('あさり','魚','g','g',1,null,null,'冷蔵'),
    ('あじ','魚','尾','g',150,null,null,'冷蔵'),
    ('あんこ','調味料','g','g',1,null,null,'常温'),
    ('いか','魚','g','g',1,null,null,'冷蔵'),
    ('いちご','果物','パック','g',300,null,null,'冷蔵'),
    ('いわし','魚','尾','g',150,null,null,'冷蔵'),
    ('うずら卵','卵・乳製品','パック','個',10,null,null,'冷蔵'),
    ('うどん','米・麺・パン','袋','g',200,null,null,'冷蔵'),
    ('えのき','野菜','袋','g',100,null,null,'冷蔵'),
    ('えび','魚','g','g',1,null,null,'冷蔵'),
    ('おから','大豆製品','g','g',1,null,null,'冷蔵'),
    ('かつお','魚','g','g',1,null,null,'冷蔵'),
    ('かぶ','野菜','個','g',100,null,null,'野菜室'),
    ('かぼちゃ','野菜','個','g',1500,null,null,'野菜室'),
    ('からし','調味料','g','g',1,null,null,'常温'),
    ('きくらげ','乾物・缶詰','g','g',1,null,null,'常温'),
    ('きなこ','米・麺・パン','g','g',1,null,null,'常温'),
    ('きゅうり','野菜','本','g',100,null,null,'野菜室'),
    ('こしょう','調味料','g','g',1,null,null,'常温'),
    ('ごぼう','野菜','本','g',150,null,null,'野菜室'),
    ('ごま','乾物・缶詰','g','g',1,null,null,'常温'),
    ('ごま油','調味料','本','ml',600,null,null,'常温'),
    ('さつまいも','野菜','本','g',250,null,null,'常温'),
    ('さといも','野菜','個','g',50,null,null,'野菜室'),
    ('さば','魚','尾','g',150,null,null,'冷蔵'),
    ('さば缶','乾物・缶詰','缶','g',190,null,null,'常温'),
    ('さんま','魚','尾','g',150,null,null,'冷蔵'),
    ('しいたけ','野菜','個','g',20,null,null,'野菜室'),
    ('しめじ','野菜','パック','g',100,null,null,'冷蔵'),
    ('しょうが','野菜','かけ','g',15,null,null,'常温'),
    ('しょうゆ','調味料','本','ml',1000,null,null,'常温'),
    ('しらす','魚','g','g',1,null,null,'冷蔵'),
    ('じゃがいも','野菜','個','g',150,null,null,'常温'),
    ('そうめん','米・麺・パン','g','g',1,null,null,'常温'),
    ('そば','米・麺・パン','袋','g',200,null,null,'冷蔵'),
    ('そら豆','野菜','袋','g',300,null,null,'冷蔵'),
    ('たこ','魚','g','g',1,null,null,'冷蔵'),
    ('たら','魚','切れ','g',80,null,null,'冷蔵'),
    ('だしの素','調味料','g','g',1,null,null,'常温'),
    ('とうもろこし','野菜','本','g',300,null,null,'野菜室'),
    ('なす','野菜','本','g',80,null,null,'野菜室'),
    ('なめこ','野菜','袋','g',100,null,null,'冷蔵'),
    ('にんじん','野菜','本','g',150,null,null,'野菜室'),
    ('にんにく','野菜','かけ','g',10,null,null,'常温'),
    ('はちみつ','調味料','g','g',1,null,null,'常温'),
    ('ひき肉','肉','g','g',1,null,null,'冷蔵'),
    ('ひじき','乾物・缶詰','g','g',1,null,null,'常温'),
    ('ぶどう','果物','パック','g',300,null,null,'冷蔵'),
    ('ぶり','魚','尾','g',150,null,null,'冷蔵'),
    ('ほうれん草','野菜','束','g',200,null,null,'冷蔵'),
    ('ほたて','魚','g','g',1,null,null,'冷蔵'),
    ('まいたけ','野菜','パック','g',100,null,null,'冷蔵'),
    ('まぐろ','魚','g','g',1,null,null,'冷蔵'),
    ('みかん','果物','個','g',100,null,null,'冷蔵'),
    ('みつば','野菜','束','g',30,null,null,'冷蔵'),
    ('みりん','調味料','本','ml',1000,null,null,'常温'),
    ('めんつゆ','調味料','本','ml',1000,null,null,'常温'),
    ('もち','米・麺・パン','個','g',50,null,null,'常温'),
    ('もやし','野菜','袋','g',200,null,null,'冷蔵'),
    ('りんご','果物','個','g',250,null,null,'冷蔵'),
    ('れんこん','野菜','節','g',200,null,null,'野菜室'),
    ('わかめ','乾物・缶詰','g','g',1,null,null,'常温'),
    ('わさび','調味料','g','g',1,null,null,'常温'),
    ('アスパラガス','野菜','束','g',100,null,null,'冷蔵'),
    ('アボカド','野菜','個','g',150,null,null,'冷蔵'),
    ('ウインナー','肉','本','g',20,null,null,'冷蔵'),
    ('エリンギ','野菜','パック','g',100,null,null,'冷蔵'),
    ('オクラ','野菜','袋','g',100,null,null,'冷蔵'),
    ('オリーブオイル','調味料','本','ml',600,null,null,'常温'),
    ('カリフラワー','野菜','株','g',500,null,null,'野菜室'),
    ('カレー粉','調味料','g','g',1,null,null,'常温'),
    ('キウイ','果物','個','g',100,null,null,'冷蔵'),
    ('キムチ','野菜','パック','g',300,null,null,'冷蔵'),
    ('キャベツ','野菜','玉','g',1200,null,null,'野菜室'),
    ('クリームチーズ','卵・乳製品','個','g',200,null,null,'冷蔵'),
    ('グリーンピース','野菜','袋','g',200,null,null,'冷蔵'),
    ('ケチャップ','調味料','本','g',500,null,null,'冷蔵'),
    ('ココナッツミルク','卵・乳製品','パック','ml',200,null,null,'冷蔵'),
    ('コンソメ','調味料','g','g',1,null,null,'常温'),
    ('コーヒー','調味料','g','g',1,null,null,'常温'),
    ('コーンスターチ','米・麺・パン','g','g',1,null,null,'常温'),
    ('サラダ油','調味料','本','ml',600,null,null,'常温'),
    ('ジャム','調味料','g','g',1,null,null,'常温'),
    ('スライスチーズ','卵・乳製品','枚','g',18,null,null,'冷蔵'),
    ('ズッキーニ','野菜','本','g',150,null,null,'野菜室'),
    ('ゼラチン','乾物・缶詰','g','g',1,null,null,'常温'),
    ('ソース','調味料','本','g',500,null,null,'冷蔵'),
    ('チーズ','卵・乳製品','g','g',1,null,null,'冷蔵'),
    ('ツナ缶','乾物・缶詰','缶','g',70,null,null,'常温'),
    ('トマト','野菜','個','g',150,null,null,'冷蔵'),
    ('トマト缶','乾物・缶詰','缶','g',400,null,null,'常温'),
    ('ニラ','野菜','束','g',100,null,null,'冷蔵'),
    ('ハム','肉','枚','g',20,null,null,'冷蔵'),
    ('バジル','野菜','パック','g',10,null,null,'冷蔵'),
    ('バター','卵・乳製品','個','g',200,null,null,'冷蔵'),
    ('バナナ','果物','房','g',100,null,null,'冷蔵'),
    ('バニラエッセンス','調味料','g','g',1,null,null,'常温'),
    ('パスタ','米・麺・パン','g','g',1,null,null,'常温'),
    ('パセリ','野菜','束','g',30,null,null,'冷蔵'),
    ('パプリカ','野菜','個','g',150,null,null,'野菜室'),
    ('パン粉','米・麺・パン','g','g',1,null,null,'常温'),
    ('ピザ用チーズ','卵・乳製品','g','g',1,null,null,'冷蔵'),
    ('ピーナッツ','乾物・缶詰','g','g',1,null,null,'常温'),
    ('ピーマン','野菜','個','g',30,null,null,'野菜室'),
    ('ブロッコリー','野菜','株','g',300,null,null,'野菜室'),
    ('ベーキングパウダー','米・麺・パン','g','g',1,null,null,'常温'),
    ('ベーコン','肉','枚','g',20,null,null,'冷蔵'),
    ('ホットケーキミックス','米・麺・パン','g','g',1,null,null,'常温'),
    ('ポン酢','調味料','本','ml',1000,null,null,'常温'),
    ('マッシュルーム','野菜','パック','g',100,null,null,'冷蔵'),
    ('マヨネーズ','調味料','本','g',500,null,null,'冷蔵'),
    ('ミニトマト','野菜','パック','g',200,null,null,'冷蔵'),
    ('モッツァレラチーズ','卵・乳製品','g','g',1,null,null,'冷蔵'),
    ('ヨーグルト','卵・乳製品','個','g',400,null,null,'冷蔵'),
    ('レタス','野菜','玉','g',400,null,null,'野菜室'),
    ('レモン','果物','個','g',100,null,null,'冷蔵'),
    ('七味','調味料','g','g',1,null,null,'常温'),
    ('中華麺','米・麺・パン','袋','g',200,null,null,'冷蔵'),
    ('乾燥わかめ','乾物・缶詰','g','g',1,null,null,'常温'),
    ('切り干し大根','乾物・缶詰','g','g',1,null,null,'常温'),
    ('卵','卵・乳製品','個','g',80,'パック',10,'冷蔵'),
    ('厚揚げ','大豆製品','枚','g',150,null,null,'冷蔵'),
    ('合いびき肉','肉','g','g',1,null,null,'冷蔵'),
    ('味噌','調味料','パック','g',750,null,null,'冷蔵'),
    ('唐辛子','調味料','g','g',1,null,null,'常温'),
    ('塩','調味料','袋','g',1000,null,null,'常温'),
    ('大根','野菜','本','g',1000,null,null,'野菜室'),
    ('寒天','乾物・缶詰','g','g',1,null,null,'常温'),
    ('小ねぎ','野菜','束','g',50,null,null,'冷蔵'),
    ('小松菜','野菜','束','g',200,null,null,'冷蔵'),
    ('小麦粉','米・麺・パン','g','g',1,null,null,'常温'),
    ('山椒','調味料','g','g',1,null,null,'常温'),
    ('干ししいたけ','乾物・缶詰','g','g',1,null,null,'常温'),
    ('抹茶','調味料','g','g',1,null,null,'常温'),
    ('昆布','乾物・缶詰','g','g',1,null,null,'常温'),
    ('春巻きの皮','米・麺・パン','枚','g',10,null,null,'冷蔵'),
    ('春菊','野菜','束','g',150,null,null,'冷蔵'),
    ('春雨','米・麺・パン','g','g',1,null,null,'常温'),
    ('木綿豆腐','大豆製品','丁','g',300,null,null,'冷蔵'),
    ('枝豆','野菜','袋','g',300,null,null,'冷蔵'),
    ('梅干し','野菜','個','g',10,null,null,'野菜室'),
    ('梨','果物','個','g',300,null,null,'冷蔵'),
    ('水菜','野菜','束','g',150,null,null,'冷蔵'),
    ('油揚げ','大豆製品','枚','g',30,null,null,'冷蔵'),
    ('海苔','乾物・缶詰','g','g',1,null,null,'常温'),
    ('焼きそば麺','米・麺・パン','袋','g',200,null,null,'冷蔵'),
    ('片栗粉','米・麺・パン','g','g',1,null,null,'常温'),
    ('牛ひき肉','肉','g','g',1,null,null,'冷蔵'),
    ('牛バラ肉','肉','g','g',1,null,null,'冷蔵'),
    ('牛乳','卵・乳製品','パック','ml',1000,null,null,'冷蔵'),
    ('牛切り落とし','肉','g','g',1,null,null,'冷蔵'),
    ('牛肉','肉','g','g',1,null,null,'冷蔵'),
    ('玉ねぎ','野菜','個','g',200,null,null,'常温'),
    ('生クリーム','卵・乳製品','パック','ml',200,null,null,'冷蔵'),
    ('白ごま','乾物・缶詰','g','g',1,null,null,'常温'),
    ('白菜','野菜','玉','g',2000,null,null,'野菜室'),
    ('砂糖','調味料','袋','g',1000,null,null,'常温'),
    ('米','米・麺・パン','合','g',150,'kg',6.67,'常温'),
    ('粉チーズ','卵・乳製品','g','g',1,null,null,'冷蔵'),
    ('紅茶','調味料','g','g',1,null,null,'常温'),
    ('納豆','大豆製品','パック','g',45,null,null,'冷蔵'),
    ('絹豆腐','大豆製品','丁','g',300,null,null,'冷蔵'),
    ('緑茶','調味料','g','g',1,null,null,'常温'),
    ('豆乳','卵・乳製品','パック','ml',1000,null,null,'冷蔵'),
    ('豆腐','大豆製品','丁','g',300,null,null,'冷蔵'),
    ('豆苗','野菜','パック','g',100,null,null,'冷蔵'),
    ('豚こま切れ肉','肉','g','g',1,null,null,'冷蔵'),
    ('豚ひき肉','肉','g','g',1,null,null,'冷蔵'),
    ('豚バラ肉','肉','g','g',1,null,null,'冷蔵'),
    ('豚ロース','肉','g','g',1,null,null,'冷蔵'),
    ('豚肉','肉','g','g',1,null,null,'冷蔵'),
    ('貝割れ大根','野菜','パック','g',50,null,null,'冷蔵'),
    ('酒','調味料','本','ml',1000,null,null,'常温'),
    ('酢','調味料','本','ml',1000,null,null,'常温'),
    ('長ねぎ','野菜','本','g',100,null,null,'野菜室'),
    ('長芋','野菜','本','g',500,null,null,'野菜室'),
    ('青じそ','野菜','枚','g',1,null,null,'冷蔵'),
    ('青のり','乾物・缶詰','g','g',1,null,null,'常温'),
    ('食パン','米・麺・パン','枚','g',60,'斤',6,'常温'),
    ('餃子の皮','米・麺・パン','枚','g',10,null,null,'冷蔵'),
    ('高野豆腐','大豆製品','個','g',15,null,null,'常温'),
    ('鮭','魚','切れ','g',80,null,null,'冷蔵'),
    ('鮭フレーク','乾物・缶詰','g','g',1,null,null,'常温'),
    ('鶏がらスープの素','調味料','g','g',1,null,null,'常温'),
    ('鶏ささみ','肉','g','g',1,null,null,'冷蔵'),
    ('鶏ひき肉','肉','g','g',1,null,null,'冷蔵'),
    ('鶏むね肉','肉','g','g',1,null,null,'冷蔵'),
    ('鶏もも肉','肉','g','g',1,null,null,'冷蔵'),
    ('鶏肉','肉','g','g',1,null,null,'冷蔵'),
    ('麩','乾物・缶詰','g','g',1,null,null,'常温'),
    ('黒ごま','乾物・缶詰','g','g',1,null,null,'常温')
)
update public.ingredients i
set category = m.category,
    unit = m.unit,
    base_unit = m.base_unit,
    standard_amount = m.standard_amount,
    sub_unit = m.sub_unit,
    sub_unit_amount = m.sub_unit_amount,
    storage_type = coalesce(i.storage_type, m.storage_type)
from m
where i.scope = 'master' and i.name = m.name;

-- 2) フォールバック: マッピングに無い master 食材も NULL が残らないようにする
--    category の表記ゆれを統一（アプリ側 categoryRank / emojiFor が拾える語に寄せる）
update public.ingredients set category = case
    when category ilike '%野菜%' or category ilike '%きのこ%' then '野菜'
    when category ilike '%肉%' then '肉'
    when category ilike '%魚%' or category ilike '%海鮮%' or category ilike '%水産%' then '魚'
    when category ilike '%卵%' or category ilike '%乳%' or category ilike '%チーズ%' then '卵・乳製品'
    when category ilike '%豆%' then '大豆製品'
    when category ilike '%果%' or category ilike '%フルーツ%' then '果物'
    when category ilike '%米%' or category ilike '%麺%' or category ilike '%パン%' or category ilike '%穀%' then '米・麺・パン'
    when category ilike '%調味%' then '調味料'
    when category ilike '%乾物%' or category ilike '%缶%' then '乾物・缶詰'
    else 'その他'
  end
where scope = 'master' and (category is null or category not in
  ('野菜','肉','魚','卵・乳製品','大豆製品','果物','米・麺・パン','調味料','乾物・缶詰','その他'));

-- unit / base_unit / standard_amount のカテゴリ別デフォルト
update public.ingredients set
  unit = coalesce(unit, case category
    when '肉' then 'g' when '魚' then 'g' when '調味料' then 'g'
    when '乾物・缶詰' then 'g' else '個' end),
  base_unit = coalesce(base_unit, case category
    when '肉' then 'g' when '魚' then 'g' when '野菜' then 'g'
    when '卵・乳製品' then 'g' when '大豆製品' then 'g' when '果物' then 'g'
    when '米・麺・パン' then 'g' when '調味料' then 'g' when '乾物・缶詰' then 'g'
    else '個' end)
where scope = 'master' and (unit is null or base_unit is null);

update public.ingredients set standard_amount = case
    when unit = base_unit then 1
    when unit = 'kg' and base_unit = 'g' then 1000
    when unit = 'L' and base_unit = 'ml' then 1000
    when base_unit = 'g' then 100   -- 個/本/玉/束/袋/パック等の概算
    when base_unit = 'ml' then 500
    else 1
  end
where scope = 'master' and standard_amount is null;

-- storage_type のカテゴリ別デフォルト（既存値は尊重）
update public.ingredients set storage_type = case category
    when '乾物・缶詰' then '常温'
    when '米・麺・パン' then '常温'
    when '調味料' then '常温'
    when '野菜' then '野菜室'
    else '冷蔵'
  end
where scope = 'master' and storage_type is null;

-- 3) name_kana をひらがな表記に統一（ingredients / recipes 両方）
--    カタカナ（ァ-ヶ）→ひらがな（ぁ-ゖ）。長音符ー・中黒・はそのまま。
update public.ingredients
set name_kana = translate(name_kana,
  'ァアィイゥウェエォオカガキギクグケゲコゴサザシジスズセゼソゾタダチヂッツヅテデトドナニヌネノハバパヒビピフブプヘベペホボポマミムメモャヤュユョヨラリルレロヮワヰヱヲン',
  'ぁあぃいぅうぇえぉおかがきぎくぐけげこごさざしじすずせぜそぞただちぢっつづてでとどなにぬねのはばぱひびぴふぶぷへべぺほぼぽまみむめもゃやゅゆょよらりるれろゎわゐゑをん')
where name_kana ~ '[ァ-ヶ]';

update public.recipes
set name_kana = translate(name_kana,
  'ァアィイゥウェエォオカガキギクグケゲコゴサザシジスズセゼソゾタダチヂッツヅテデトドナニヌネノハバパヒビピフブプヘベペホボポマミムメモャヤュユョヨラリルレロヮワヰヱヲン',
  'ぁあぃいぅうぇえぉおかがきぎくぐけげこごさざしじすずせぜそぞただちぢっつづてでとどなにぬねのはばぱひびぴふぶぷへべぺほぼぽまみむめもゃやゅゆょよらりるれろゎわゐゑをん')
where name_kana ~ '[ァ-ヶ]';

-- name_kana_plain（清音化した検索用）もひらがなに揃える
update public.ingredients
set name_kana_plain = translate(name_kana_plain,
  'ァアィイゥウェエォオカガキギクグケゲコゴサザシジスズセゼソゾタダチヂッツヅテデトドナニヌネノハバパヒビピフブプヘベペホボポマミムメモャヤュユョヨラリルレロヮワヰヱヲン',
  'ぁあぃいぅうぇえぉおかがきぎくぐけげこごさざしじすずせぜそぞただちぢっつづてでとどなにぬねのはばぱひびぴふぶぷへべぺほぼぽまみむめもゃやゅゆょよらりるれろゎわゐゑをん')
where name_kana_plain ~ '[ァ-ヶ]';

-- name_kana が NULL で、name 自体がかなのみの場合は name をひらがな化して入れる
-- （漢字名の読みは推測しない）
update public.ingredients
set name_kana = translate(name,
  'ァアィイゥウェエォオカガキギクグケゲコゴサザシジスズセゼソゾタダチヂッツヅテデトドナニヌネノハバパヒビピフブプヘベペホボポマミムメモャヤュユョヨラリルレロヮワヰヱヲン',
  'ぁあぃいぅうぇえぉおかがきぎくぐけげこごさざしじすずせぜそぞただちぢっつづてでとどなにぬねのはばぱひびぴふぶぷへべぺほぼぽまみむめもゃやゅゆょよらりるれろゎわゐゑをん')
where name_kana is null and name ~ '^[ぁ-んァ-ヶー・]+$';

update public.recipes
set name_kana = translate(name,
  'ァアィイゥウェエォオカガキギクグケゲコゴサザシジスズセゼソゾタダチヂッツヅテデトドナニヌネノハバパヒビピフブプヘベペホボポマミムメモャヤュユョヨラリルレロヮワヰヱヲン',
  'ぁあぃいぅうぇえぉおかがきぎくぐけげこごさざしじすずせぜそぞただちぢっつづてでとどなにぬねのはばぱひびぴふぶぷへべぺほぼぽまみむめもゃやゅゆょよらりるれろゎわゐゑをん')
where name_kana is null and name ~ '^[ぁ-んァ-ヶー・]+$';

-- 4) ユーザー個人登録食材の既存 NULL もデフォルトで埋める（今後の登録はアプリ側で入れる）
update public.ingredients set
  category = coalesce(category, 'その他'),
  unit = coalesce(unit, '個'),
  base_unit = coalesce(base_unit, '個'),
  standard_amount = coalesce(standard_amount, 1),
  storage_type = coalesce(storage_type, '冷蔵')
where scope = 'user';

-- 検証クエリ（実行後に手で確認する。すべて 0 になるのが期待値）
-- select count(*) from public.ingredients where scope='master' and
--   (category is null or unit is null or base_unit is null
--    or standard_amount is null or storage_type is null);
-- select count(*) from public.ingredients where name_kana ~ '[ァ-ヶ]';
-- select count(*) from public.recipes where name_kana ~ '[ァ-ヶ]';
-- select name, category, unit, base_unit, standard_amount, sub_unit, sub_unit_amount, storage_type
--   from public.ingredients where scope='master' order by category, name;
