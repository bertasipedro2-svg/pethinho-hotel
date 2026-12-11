do $$
declare
  v_rls boolean;
  v_active integer;
  v_invalid integer;
  v_duplicates integer;
  v_status text;
begin
  select c.relrowsecurity into v_rls
  from pg_class c
  join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public' and c.relname = 'services';

  if coalesce(v_rls,false) = false then
    raise exception 'HOMOLOGATION_BLOCK: public.services must keep RLS enabled';
  end if;

  select active_service_count, active_invalid_duration_count, active_duplicate_name_row_count, readiness_status
    into v_active, v_invalid, v_duplicates, v_status
  from public.admin_service_catalog_readiness;

  if v_active is null or v_invalid is null or v_duplicates is null or v_status is null then
    raise exception 'HOMOLOGATION_BLOCK: service readiness read model returned nulls';
  end if;

  if v_invalid > 0 or v_duplicates > 0 then
    raise exception 'HOMOLOGATION_BLOCK: service catalog not ready (active=% invalid_duration=% duplicate_names=% status=%)',
      v_active, v_invalid, v_duplicates, v_status;
  end if;
end $$;