begin;

do $$
declare
  v_relkind "char";
  v_security_invoker boolean;
  v_data_quality_passed boolean;
  v_blockers text[];
begin
  select c.relkind, coalesce((c.reloptions @> array['security_invoker=true']), false)
    into v_relkind, v_security_invoker
  from pg_class c
  join pg_namespace n on n.oid = c.relnamespace
  where n.nspname='public' and c.relname='admin_operational_quality_summary';

  if v_relkind <> 'v' then raise exception 'expected view'; end if;
  if not v_security_invoker then raise exception 'expected security_invoker=true'; end if;

  select data_quality_passed, blockers
    into v_data_quality_passed, v_blockers
  from public.admin_operational_quality_summary;

  if v_data_quality_passed is null then raise exception 'data_quality_passed must not be null'; end if;
  if v_blockers is null then raise exception 'blockers must not be null'; end if;
end $$;

rollback;