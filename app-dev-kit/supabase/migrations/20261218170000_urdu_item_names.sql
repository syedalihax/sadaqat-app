update public.items
set name = case name
  when 'Purana' then 'پرانا'
  when 'Ret' then 'ریت'
  when 'Bajri' then 'باجری'
  when 'Int' then 'اینٹ'
  when 'Kachra' then 'کچرا'
  else name
end
where name in ('Purana', 'Ret', 'Bajri', 'Int', 'Kachra');
