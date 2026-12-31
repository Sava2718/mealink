-- 食材マスタ追加（2026-12-31、定番レシピ追加第2弾の材料。実行済み（2026-12-31、master 297→342、45件追加））
-- しょうゆ・塩・砂糖等の基本調味料がマスタに無く、過去のレシピ材料から落ちていたため合わせて追加
-- 冪等: normalized_name が既存（master）と重なる行は入れない。標準量・日持ちは概算
-- 20261231_add_recipes_bulk2.sql より先に実行すること
insert into public.ingredients (name, normalized_name, name_kana, name_kana_plain, category, unit, base_unit, standard_amount, sub_unit, sub_unit_amount, storage_type, default_shelf_days, scope, status)
select v.name, lower(btrim(v.name)), v.name_kana, v.name_kana_plain, v.category, v.unit, v.base_unit, v.standard_amount, v.sub_unit, v.sub_unit_amount::numeric, v.storage_type, v.default_shelf_days, 'master', 'active'
from (values
  ('カシューナッツ','かしゅーなっつ','かしゅーなっつ','乾物・缶詰','g','g',1,null,null,'pantry',90),
  ('小豆','あずき','あすき','乾物・缶詰','g','g',1,null,null,'pantry',365),
  ('しらたき','しらたき','しらたき','加工食品','袋','g',200,null,null,'fridge',60),
  ('たくあん','たくあん','たくあん','加工食品','本','g',300,null,null,'fridge',30),
  ('ちくわ','ちくわ','ちくわ','加工食品','本','g',30,null,null,'fridge',7),
  ('はんぺん','はんぺん','はんへん','加工食品','枚','g',100,null,null,'fridge',7),
  ('栗','くり','くり','果物','個','g',20,null,null,'fridge',7),
  ('シュウマイの皮','しゅうまいのかわ','しゅうまいのかわ','米・麺・パン','枚','g',4,null,null,'fridge',4),
  ('バゲット','ばげっと','はけっと','米・麺・パン','本','g',250,null,null,'pantry',2),
  ('ピザ生地','ぴざきじ','ひさきし','米・麺・パン','枚','g',150,null,null,'fridge',7),
  ('フォー','ふぉー','ふぉー','米・麺・パン','g','g',1,null,null,'pantry',365),
  ('もち米','もちごめ','もちこめ','米・麺・パン','合','g',150,'kg',6.67,'pantry',180),
  ('ライスペーパー','らいすぺーぱー','らいすへーはー','米・麺・パン','枚','g',10,null,null,'pantry',365),
  ('ラザニア','らざにあ','らさにあ','米・麺・パン','枚','g',18,null,null,'pantry',365),
  ('牛ステーキ肉','ぎゅうすてーきにく','きゅうすてーきにく','肉','枚','g',150,null,null,'fridge',3),
  ('鶏手羽先','とりてばさき','とりてはさき','肉','パック','g',400,'本',0.125,'fridge',3),
  ('お好みソース','おこのみそーす','おこのみそーす','調味料','本','ml',300,null,null,'fridge',90),
  ('カレー粉','かれーこ','かれーこ','調味料','個','g',40,null,null,'pantry',365),
  ('ケチャップ','けちゃっぷ','けちゃっふ','調味料','本','g',500,null,null,'fridge',90),
  ('こしょう','こしょう','こしょう','調味料','個','g',20,null,null,'pantry',365),
  ('しょうゆ','しょうゆ','しょうゆ','調味料','本','ml',1000,null,null,'pantry',365),
  ('はちみつ','はちみつ','はちみつ','調味料','本','g',250,null,null,'pantry',730),
  ('バニラエッセンス','ばにらえっせんす','はにらえっせんす','調味料','本','ml',30,null,null,'pantry',365),
  ('ポン酢','ぽんず','ほんす','調味料','本','ml',500,null,null,'fridge',180),
  ('マヨネーズ','まよねーず','まよねーす','調味料','本','g',400,null,null,'fridge',60),
  ('みりん','みりん','みりん','調味料','本','ml',1000,null,null,'pantry',365),
  ('めんつゆ','めんつゆ','めんつゆ','調味料','本','ml',500,null,null,'fridge',60),
  ('わさび','わさび','わさひ','調味料','個','g',40,null,null,'fridge',180),
  ('味噌','みそ','みそ','調味料','パック','g',750,null,null,'fridge',180),
  ('唐辛子','とうがらし','とうからし','調味料','袋','g',10,null,null,'pantry',365),
  ('塩','しお','しお','調味料','袋','g',1000,null,null,'pantry',1825),
  ('砂糖','さとう','さとう','調味料','袋','g',1000,null,null,'pantry',1825),
  ('酢','す','す','調味料','本','ml',500,null,null,'pantry',365),
  ('ゴーヤ','ごーや','こーや','野菜','本','g',250,null,null,'fridge',5),
  ('サンチュ','さんちゅ','さんちゅ','野菜','袋','g',50,null,null,'fridge',4),
  ('パクチー','ぱくちー','はくちー','野菜','束','g',50,null,null,'fridge',4),
  ('みょうが','みょうが','みょうか','野菜','個','g',15,null,null,'fridge',7),
  ('菜の花','なのはな','なのはな','野菜','束','g',200,null,null,'fridge',3),
  ('いくら','いくら','いくら','魚','パック','g',80,null,null,'fridge',5),
  ('かき','かき','かき','魚','パック','g',150,null,null,'fridge',2),
  ('かれい','かれい','かれい','魚','切れ','g',120,null,null,'fridge',2),
  ('しじみ','しじみ','ししみ','魚','パック','g',200,null,null,'fridge',2),
  ('たらこ','たらこ','たらこ','魚','腹','g',60,null,null,'fridge',7),
  ('はまぐり','はまぐり','はまくり','魚','個','g',50,null,null,'fridge',2),
  ('鯛','たい','たい','魚','切れ','g',80,null,null,'fridge',2)
) as v(name, name_kana, name_kana_plain, category, unit, base_unit, standard_amount, sub_unit, sub_unit_amount, storage_type, default_shelf_days)
where not exists (select 1 from public.ingredients i where i.scope='master' and i.normalized_name = lower(btrim(v.name)));
