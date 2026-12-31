-- 単位換算の是正 + 主材料の補完（実行済み（2026-12-31、換算できない材料0件、主材料13行補完、master食材343→344））
-- 1) 食材マスタの基準単位の修正 2) 換算できない単位で書かれた既存レシピ131行の変換 3) 主材料が抜けていた12レシピの補完
-- 4) 不足判定ビューに単位換算を追加（InventoryDeductionService.swift の UnitConverter と同じ規則）
-- 冪等: 旧単位・未登録の行だけを対象にするので再実行可能。換算量は概算、元の表記は note に残す
begin;

-- 1. 食材マスタ
update public.ingredients set base_unit='g', standard_amount=1 where scope='master' and name in ('かつお節','桜えび','すりごま') and unit='g' and base_unit='個';
update public.ingredients set base_unit='g', standard_amount=200 where scope='master' and name='コーン缶' and base_unit='個';
update public.ingredients set base_unit='g', standard_amount=120 where scope='master' and name='ミックスビーンズ缶' and base_unit='個';
update public.ingredients set unit='本' where scope='master' and name='バナナ' and unit='房' and standard_amount=100;
update public.ingredients set unit='切れ', standard_amount=80 where scope='master' and name='ぶり' and unit='尾';
insert into public.ingredients (name, normalized_name, name_kana, name_kana_plain, category, unit, base_unit, standard_amount, storage_type, default_shelf_days, scope, status)
select '明太子','明太子','めんたいこ','めんたいこ','魚','腹','g',60,'fridge',7,'master','active'
where not exists (select 1 from public.ingredients where scope='master' and normalized_name='明太子');

-- 2. レシピ材料の単位（recipe が null の行は全レシピ共通、指定ありはそのレシピだけ）
update public.recipe_ingredients ri
set amount = round(ri.amount * v.factor, 2), unit = v.new_unit,
    note = case when v.keep then coalesce(ri.note, '約' || trim_scale(ri.amount) || ri.unit) else ri.note end
from (values
  ('うどん',null,'玉',1,'袋',false), ('中華麺',null,'玉',1,'袋',false), ('焼きそば麺',null,'玉',1,'袋',false),
  ('にんにく',null,'片',1,'かけ',false), ('にんにく',null,'個',1,'かけ',false), ('しょうが',null,'片',1,'かけ',false),
  ('鮭',null,'切',1,'切れ',false), ('鮭',null,'枚',1,'切れ',false), ('ぶり',null,'切',1,'切れ',false),
  ('しいたけ',null,'枚',1,'個',false), ('にんじん',null,'個',1,'本',false),
  ('しいたけ','中華丼','パック',5,'個',true), ('しいたけ','鍋焼きうどん','パック',1,'個',false),
  ('えび','天丼','尾',20,'g',true), ('えび','茶碗蒸し','尾',10,'g',true),
  ('さば',null,'切',0.5,'尾',true), ('オクラ',null,'本',0.1,'袋',true), ('かまぼこ',null,'枚',0.1,'本',true),
  ('ししとう',null,'本',0.1,'袋',true), ('そうめん',null,'束',50,'g',true), ('バジル',null,'枚',0.5,'g',true),
  ('ほうれん草',null,'株',0.2,'束',true), ('小松菜',null,'株',0.2,'束',true), ('マッシュルーム',null,'個',15,'g',true),
  ('ヨーグルト',null,'大さじ',15,'g',true), ('レタス',null,'枚',30,'g',true), ('わかめ',null,'大さじ',3,'g',true),
  ('小ねぎ',null,'本',0.1,'束',true), ('青ねぎ',null,'本',0.1,'束',true), ('干ししいたけ',null,'個',3,'g',true),
  ('昆布',null,'cm',0.6,'g',true), ('海苔',null,'枚',3,'g',true), ('焼き豚',null,'枚',15,'g',true),
  ('米',null,'膳',0.5,'合',true), ('米',null,'カップ',1.13,'合',true), ('粉チーズ',null,'大さじ',6,'g',true),
  ('銀杏',null,'個',2,'g',true), ('長ねぎ',null,'cm',0.02,'本',true)
) as v(ingredient, recipe, old_unit, factor, new_unit, keep),
  public.ingredients i, public.recipes r
where i.id = ri.ingredient_id and r.id = ri.recipe_id and i.scope='master' and r.scope='master'
  and i.name = v.ingredient and ri.unit = v.old_unit and (v.recipe is null or r.name = v.recipe);

-- 3. 主材料の補完（手順文・元データに量があるものはその量、無いものは note に「目安」）
insert into public.recipe_ingredients (recipe_id, ingredient_id, unit, amount, note)
select r.id, i.id, v.unit, v.amount, v.note
from (values
  ('餃子','餃子の皮','枚',20,'目安'), ('明太子パスタ','明太子','腹',0.5,'目安'), ('豚キムチ','キムチ','g',100,null),
  ('コーンスープ','コーン缶','缶',1,null), ('天津飯','カニカマ','パック',0.5,'目安'), ('ロールキャベツ','卵','個',1,'目安'),
  ('チキン南蛮','玉ねぎ','個',0.25,'目安'), ('ハヤシライス','トマト缶','缶',0.5,null),
  ('ビーフシチューオンライスグラタン','牛切り落とし','g',200,null), ('なめこと豆腐のみそ汁','絹豆腐','丁',0.5,null),
  ('豆腐とわかめのみそ汁','絹豆腐','丁',0.5,null), ('豆腐とわかめのみそ汁','わかめ','g',5,'乾燥'),
  ('コーヒーゼリー','インスタントコーヒー','g',6,'コーヒー400ml分の目安')
) as v(recipe, ingredient, unit, amount, note)
join public.recipes r on r.scope='master' and r.name=v.recipe
join public.ingredients i on i.scope='master' and i.status='active' and i.name=v.ingredient
where not exists (select 1 from public.recipe_ingredients e where e.recipe_id=r.id and e.ingredient_id=i.id);

-- 4. 単位1つあたりの基準単位量。換算できなければ null（UnitConverter.baseAmountPerUnit と同じ規則）
create or replace function public.ingredient_base_per_unit(u text, main_unit text, base_unit text, standard_amount numeric, sub_unit text, sub_unit_amount numeric)
returns numeric language sql immutable set search_path = '' as $$
  select case
    when u is null or btrim(u) in ('', '適量') then null
    when base_unit is null or base_unit = '' then case when btrim(u) = main_unit then 1 end
    when btrim(u) = base_unit then 1
    when btrim(u) = main_unit and standard_amount > 0 then standard_amount
    when btrim(u) = sub_unit and sub_unit_amount > 0 and standard_amount > 0 then sub_unit_amount * standard_amount
    when btrim(u) = '本' and main_unit = 'パック' and base_unit = 'ml' and standard_amount > 0 then standard_amount
    when btrim(u) = 'kg' and base_unit = 'g' then 1000
    when btrim(u) = 'L' and base_unit = 'ml' then 1000
    when btrim(u) = '大さじ' and base_unit = 'ml' then 15
    when btrim(u) = '小さじ' and base_unit = 'ml' then 5
  end
$$;

-- 在庫を基準単位に換算して合計し、レシピの単位に戻して比べる。
-- 在庫行の単位が換算できない時（キャベツ「1個」等）はメイン単位の数量とみなす
create or replace view public.v_recipe_requirements_with_stock as
select
  ri.recipe_id,
  ri.ingredient_id,
  i.name as ingredient_name,
  ri.amount as required_amount,
  ri.unit as required_unit,
  coalesce(s.in_stock, 0) as in_stock_amount,
  case
    when i.category = '調味料' then
      case when inv.ingredient_id is not null then 0 else ri.amount end
    when ri.amount is null then null
    else greatest(round(ri.amount - coalesce(s.in_stock, 0), 3), 0)
  end as shortage_amount,
  i.category as ingredient_category
from public.recipe_ingredients ri
join public.ingredients i on i.id = ri.ingredient_id
left join (
  select n.ingredients_id as ingredient_id,
    sum(n.quantity * coalesce(
      public.ingredient_base_per_unit(n.unit, g.unit, g.base_unit, g.standard_amount, g.sub_unit, g.sub_unit_amount),
      public.ingredient_base_per_unit(g.unit, g.unit, g.base_unit, g.standard_amount, g.sub_unit, g.sub_unit_amount), 1)) as stock_base
  from public.inventory n
  join public.ingredients g on g.id = n.ingredients_id
  group by n.ingredients_id
) inv on inv.ingredient_id = ri.ingredient_id
left join lateral (
  select round(inv.stock_base / coalesce(
    public.ingredient_base_per_unit(ri.unit, i.unit, i.base_unit, i.standard_amount, i.sub_unit, i.sub_unit_amount),
    public.ingredient_base_per_unit(i.unit, i.unit, i.base_unit, i.standard_amount, i.sub_unit, i.sub_unit_amount), 1), 3) as in_stock
) s on true;

commit;
