-- Homologation contract for admin_homologation_next_actions
begin;

do $$
declare
  v_relkind "char";
  v_security_invoker boolean;
  v_rows bigint;
begin
  select c.relkind into v_relkind
  from pg_class c
  join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public'
    and c.relname = 'admin_homologation_next_actions';

  if v_relkind <> 'v' then
    raise exception 'expected public.admin_homologation_next_actions to be a view';
  end if;

  select c.reloptions @> array['security_invoker=true']
    into v_security_invoker
  from pg_class c
  join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public'
    and c.relname = 'admin_homologation_next_actions';

  if not coalesce(v_security_invoker, false) then
    raise exception 'expected security_invoker=true';
  end if;

  select count(*) into v_rows
  from public.admin_homologation_next_actions;

  if v_rows < 1 then
    raise exception 'expected at least one blocking next action in current seed state';
  end if;
end $$;

rollback;
