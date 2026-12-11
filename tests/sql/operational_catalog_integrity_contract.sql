do $$
declare
  missing_tables integer;
  invalid_services integer;
  invalid_accommodations integer;
  duplicate_service_names integer;
  duplicate_accommodation_names integer;
begin
  select count(*) into missing_tables
  from (values ('services'),('accommodations')) as required(table_name)
  where not exists (
    select 1 from information_schema.tables t
    where t.table_schema='public' and t.table_name=required.table_name
  );
  if missing_tables <> 0 then
    raise exception 'operational_catalog_missing_tables=%', missing_tables;
  end if;

  select count(*) into invalid_services
  from public.services
  where active=true
    and (price_cents is null or price_cents < 0 or duration_minutes is null or duration_minutes <= 0 or length(btrim(name))=0);
  if invalid_services <> 0 then
    raise exception 'invalid_active_services=%', invalid_services;
  end if;

  select count(*) into invalid_accommodations
  from public.accommodations
  where active=true
    and (capacity is null or capacity <= 0 or length(btrim(name))=0);
  if invalid_accommodations <> 0 then
    raise exception 'invalid_active_accommodations=%', invalid_accommodations;
  end if;

  select count(*) into duplicate_service_names
  from (
    select lower(btrim(name)) as normalized_name
    from public.services
    group by lower(btrim(name))
    having count(*) > 1
  ) duplicates;
  if duplicate_service_names <> 0 then
    raise exception 'duplicate_service_names=%', duplicate_service_names;
  end if;

  select count(*) into duplicate_accommodation_names
  from (
    select lower(btrim(name)) as normalized_name
    from public.accommodations
    group by lower(btrim(name))
    having count(*) > 1
  ) duplicates;
  if duplicate_accommodation_names <> 0 then
    raise exception 'duplicate_accommodation_names=%', duplicate_accommodation_names;
  end if;

  raise notice 'operational_catalog_integrity_contract_passed';
end $$;