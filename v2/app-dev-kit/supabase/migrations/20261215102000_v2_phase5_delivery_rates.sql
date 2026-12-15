insert into public.item_prices(item_id,unit,rate,sort_order)
select i.id,p.unit,p.rate,p.sort_order
from public.items i
cross join lateral (select * from (values
 ('redi',300::numeric,1),('zarang',300::numeric,2),
 ('tractor single',5500::numeric,3),('dabala',8500::numeric,4),
 ('double',11000::numeric,5),('dumper',24000::numeric,6)
) p(unit,rate,sort_order)) p
where i.name='Ret'
  and not exists (
    select 1 from public.item_prices ip
    where ip.item_id=i.id and ip.unit=p.unit
  );

insert into public.item_prices(item_id,unit,rate,sort_order)
select i.id,'brick',20::numeric,1
from public.items i
where i.name='Int'
  and not exists (
    select 1 from public.item_prices ip
    where ip.item_id=i.id and ip.unit='brick'
  );

insert into public.item_prices(item_id,unit,rate,sort_order)
select i.id,p.unit,p.rate,p.sort_order
from public.items i
cross join lateral (select * from (values
 ('tractor single',5000::numeric,1),('dabala',7500::numeric,2),
 ('double',10000::numeric,3),('dumper',22000::numeric,4)
) p(unit,rate,sort_order)) p
where i.name='Bajri'
  and not exists (
    select 1 from public.item_prices ip
    where ip.item_id=i.id and ip.unit=p.unit
  );
