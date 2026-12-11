do $$
declare
  v_is_not_valid boolean;
  v_anon_insert integer;
  v_anon_update integer;
begin
  select convalidated = false
    into v_is_not_valid
  from pg_constraint
  where conname = 'services_duration_positive_not_null_ck'
    and conrelid = 'public.services'::regclass;

  if coalesce(v_is_not_valid, false) is not true then
    raise exception 'SERVICE_DURATION_GUARD_CONTRACT_FAILED: constraint must remain NOT VALID until legacy rows are repaired';
  end if;

  select count(*) into v_anon_insert
  from information_schema.role_table_grants
  where table_schema='public' and table_name='services'
    and grantee='anon' and privilege_type='INSERT';

  select count(*) into v_anon_update
  from information_schema.role_table_grants
  where table_schema='public' and table_name='services'
    and grantee='anon' and privilege_type='UPDATE';

  if v_anon_insert > 0 or v_anon_update > 0 then
    raise exception 'SERVICE_DURATION_GUARD_CONTRACT_FAILED: anon must not write services';
  end if;
end $$;