do $$
declare
  v_security_invoker boolean;
  v_anon_select integer;
  v_invalid_count bigint;
begin
  select (c.reloptions @> array['security_invoker=true'])
    into v_security_invoker
  from pg_class c
  where c.oid = 'public.admin_homologation_blockers_summary'::regclass;

  if coalesce(v_security_invoker, false) is not true then
    raise exception 'ADMIN_HOMOLOGATION_BLOCKERS_CONTRACT_FAILED: security_invoker must be enabled';
  end if;

  select count(*) into v_anon_select
  from information_schema.role_table_grants
  where table_schema='public'
    and table_name='admin_homologation_blockers_summary'
    and grantee='anon'
    and privilege_type='SELECT';

  if v_anon_select > 0 then
    raise exception 'ADMIN_HOMOLOGATION_BLOCKERS_CONTRACT_FAILED: anon must not read the blocker summary';
  end if;

  select count(*) into v_invalid_count
  from public.admin_homologation_blockers_summary
  where blocker_count <= 0;

  if v_invalid_count > 0 then
    raise exception 'ADMIN_HOMOLOGATION_BLOCKERS_CONTRACT_FAILED: blocker_count must be positive';
  end if;
end $$;
