-- Homologation contract for the daily finance summary read model.
do $$
declare
  v_security_invoker boolean;
  v_anon_privileges integer;
  v_rows integer;
begin
  select c.reloptions @> array['security_invoker=true']
    into v_security_invoker
  from pg_class c
  join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public'
    and c.relname = 'admin_finance_daily_summary';

  if coalesce(v_security_invoker,false) is not true then
    raise exception 'admin_finance_daily_summary must use security_invoker=true';
  end if;

  select count(*) into v_anon_privileges
  from information_schema.role_table_grants
  where table_schema = 'public'
    and table_name = 'admin_finance_daily_summary'
    and grantee = 'anon'
    and privilege_type in ('SELECT','INSERT','UPDATE','DELETE');

  if v_anon_privileges <> 0 then
    raise exception 'anon must not have privileges on admin_finance_daily_summary';
  end if;

  select count(*) into v_rows from public.admin_finance_daily_summary;
  if v_rows < 0 then
    raise exception 'unreachable row count assertion';
  end if;
end $$;
