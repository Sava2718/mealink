alter table public.leftover_stock add column if not exists remaining_ratio numeric;

update public.leftover_stock
set remaining_ratio = case
  when remaining_ratio is not null then least(greatest(remaining_ratio, 0), 1)
  when remaining_percent is not null then least(greatest(remaining_percent / 100.0, 0), 1)
  else 1
end;

alter table public.leftover_stock alter column remaining_ratio set default 1;
alter table public.leftover_stock alter column remaining_ratio set not null;

alter table public.leftover_stock drop constraint if exists leftover_stock_remaining_ratio_check;
alter table public.leftover_stock
add constraint leftover_stock_remaining_ratio_check
check (remaining_ratio >= 0 and remaining_ratio <= 1);

alter table public.leftover_stock drop constraint if exists leftover_stock_remaining_percent_check;
alter table public.leftover_stock drop column if exists remaining_percent;
