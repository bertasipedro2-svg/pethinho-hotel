do $$
declare
  v_count integer;
begin
  select count(*) into v_count
  from public.admin_service_catalog_blockers
  where blocker_code is null;

  if v_count > 0 then
    raise exception 'CATALOG_BLOCKER_CONTRACT_FAILED: blocker rows must have blocker_code';
  end if;

  if exists (
    select 1
    from public.admin_service_catalog_blockers
    where active is distinct from true
  ) then
    raise exception 'CATALOG_BLOCKER_CONTRACT_FAILED: only active services may appear';
  end if;
end $$;