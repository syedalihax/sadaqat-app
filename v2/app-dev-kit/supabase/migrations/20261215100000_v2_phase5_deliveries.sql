insert into public.vehicles(name,type,driver_name)
select v.name,v.type,v.driver_name
from (values
  ('Tractor 1','tractor','Syed Ali'),
  ('Tractor 2','tractor','Syed Ali'),
  ('Dumper','dumper','Syed Ahmed')
) v(name,type,driver_name)
where not exists (select 1 from public.vehicles x where x.name=v.name);

insert into public.items(name,default_unit,default_rate,kind)
select i.name,i.unit,i.rate,i.kind
from (values
  ('Ret','redi',300::numeric,'product'),
  ('Int','brick',20::numeric,'product'),
  ('Bajri','tractor single',5000::numeric,'product'),
  ('Purana','tractor double',5000::numeric,'product'),
  ('Kachra','tractor single',1500::numeric,'service')
) i(name,unit,rate,kind)
where not exists (select 1 from public.items x where x.name=i.name);

insert into public.brick_marks(name)
select m.name
from (values ('NSR'),('105'),('102'),('101'),('HZR')) m(name)
where not exists (select 1 from public.brick_marks x where x.name=m.name);
