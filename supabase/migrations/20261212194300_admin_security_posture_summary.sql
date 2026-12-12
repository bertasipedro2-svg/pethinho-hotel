create or replace view public.admin_security_posture_summary
with (security_invoker = true)
as
with objects as (
  select
    c.relname as object_name,
    c.relkind as object_kind,
    coalesce((select option_value from pg_options_to_table(c.reloptions) where option_name='security_invoker'),'false') = 'true' as security_invoker_enabled,
    has_table_privilege('anon', c.oid, 'select') as anon_select_granted,
    has_table_privilege('anon', c.oid, 'insert') as anon_insert_granted,
    has_table_privilege('anon', c.oid, 'update') as anon_update_granted,
    has_table_privilege('anon', c.oid, 'delete') as anon_delete_granted
  from pg_class c
  join pg_namespace n on n.oid=c.relnamespace
  where n.nspname='public'
    and c.relname like 'admin_%'
    and c.relname <> 'admin_security_posture_summary'
    and c.relkind in ('v','r')
),
summary as (
  select
    count(*)::int as audited_object_count,
    count(*) filter (where not (anon_select_granted or anon_insert_granted or anon_update_granted or anon_delete_granted))::int as anon_denied_object_count,
    count(*) filter (where security_invoker_enabled)::int as security_invoker_object_count,
    count(*) filter (where not security_invoker_enabled)::int as missing_security_invoker_object_count,
    count(*) filter (where anon_select_granted or anon_insert_granted or anon_update_granted or anon_delete_granted)::int as anon_exposed_object_count
  from objects
)
select
  audited_object_count,
  anon_denied_object_count,
  security_invoker_object_count,
  missing_security_invoker_object_count,
  anon_exposed_object_count,
  (anon_exposed_object_count = 0 and missing_security_invoker_object_count = 0) as posture_passed,
  case
    when anon_exposed_object_count > 0 then 'anon_privilege_exposure'
    when missing_security_invoker_object_count > 0 then 'security_invoker_missing'
    else null
  end as blocking_reason
from summary;

revoke all on public.admin_security_posture_summary from anon;
grant select on public.admin_security_posture_summary to authenticated;