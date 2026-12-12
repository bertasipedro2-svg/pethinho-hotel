-- PETHINHO HOTEL — audit and harden anonymous access to admin read models
create or replace view public.admin_security_privilege_audit
with (security_invoker = true)
as
select
  c.relname as object_name,
  c.relkind as object_kind,
  has_table_privilege('anon', c.oid, 'select') as anon_select_granted,
  has_table_privilege('anon', c.oid, 'insert') as anon_insert_granted,
  has_table_privilege('anon', c.oid, 'update') as anon_update_granted,
  has_table_privilege('anon', c.oid, 'delete') as anon_delete_granted,
  coalesce((select option_value from pg_options_to_table(c.reloptions) where option_name = 'security_invoker'), '') = 'true' as security_invoker_enabled,
  (
    not has_table_privilege('anon', c.oid, 'select')
    and not has_table_privilege('anon', c.oid, 'insert')
    and not has_table_privilege('anon', c.oid, 'update')
    and not has_table_privilege('anon', c.oid, 'delete')
  ) as anon_denied,
  case
    when c.relkind = 'v'
      and coalesce((select option_value from pg_options_to_table(c.reloptions) where option_name = 'security_invoker'), '') = 'true'
      and not has_table_privilege('anon', c.oid, 'select')
      and not has_table_privilege('anon', c.oid, 'insert')
      and not has_table_privilege('anon', c.oid, 'update')
      and not has_table_privilege('anon', c.oid, 'delete')
    then 'pass'
    else 'review'
  end as audit_state
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public'
  and c.relname like 'admin_%'
  and c.relkind in ('v','r')
order by c.relname;

do $$
declare r record;
begin
  for r in
    select format('%I.%I', schemaname, viewname) as fq_name
    from pg_views
    where schemaname = 'public' and viewname like 'admin_%'
  loop
    execute 'revoke all on table ' || r.fq_name || ' from anon';
  end loop;
end
$$;

revoke all on table public.admin_security_privilege_audit from anon;
grant select on table public.admin_security_privilege_audit to authenticated;
comment on view public.admin_security_privilege_audit is 'Read-only audit of anon privileges and security_invoker posture for admin read models.';
