do $$
declare
  invalid_active_services integer;
  duplicate_service_names integer;
begin
  select count(*) into invalid_active_services
  from public.services
  where active=true
    and (
      price_cents is null
      or price_cents < 0
      or duration_minutes is null
      or duration_minutes <= 0
      or length(btrim(name))=0
    );

  select count(*) into duplicate_service_names
  from (
    select lower(btrim(name)) as normalized_name
    from public.services
    group by lower(btrim(name))
    having count(*) > 1
  ) duplicates;

  if invalid_active_services <> 0 or duplicate_service_names <> 0 then
    raise exception
      'service_catalog_not_ready: invalid_active_services=%, duplicate_service_names=%',
      invalid_active_services, duplicate_service_names;
  end if;

  raise notice 'service_catalog_readiness_contract_passed';
end $$;