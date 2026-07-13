alter table public.inventory
  add column if not exists purchased_at date not null default current_date;

-- 既存レコードは登録日を購入日とみなしてバックフィル
update public.inventory
  set purchased_at = created_at::date
  where purchased_at = current_date
    and created_at is not null;

comment on column public.inventory.purchased_at is
  '購入日。買い物リストのチェック→在庫反映、手動追加、オンボーディング時に自動設定';
