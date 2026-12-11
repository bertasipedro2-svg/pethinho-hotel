-- Homologation contract: the action queue must remain read-only and safe.
do $$
declare
  rel_kind "char";
  has_security_invoker boolean;
  authenticated_select bigint;
  anon_select bigint;
begin
  select c.relkind, coalesce((c.reloptions @> array['security_invoker=true']), false)
    into rel_kind, has_security_invoker
  from pg_class c
  join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public' and c.relname = 'admin_booking_action_queue';

  if rel_kind <> 'v' then
    raise exception 'HOMOLOGATION_BLOCK: admin_booking_action_queue is not a view';
  end if;

  if not has_security_invoker then
    raise exception 'HOMOLOGATION_BLOCK: admin_booking_action_queue must use security_invoker=true';
  end if;

  select count(*) into authenticated_select
  from information_schema.role_table_grants
  where table_schema='public' and table_name='admin_booking_action_queue'
    and grantee='authenticated' and privilege_type='SELECT';

  select count(*) into anon_select
  from information_schema.role_table_grants
  where table_schema='public' and table_name='admin_booking_action_queue'
    and grantee='anon' and privilege_type='SELECT';

  if authenticated_select = 0 then
    raise exception 'HOMOLOGATION_BLOCK: authenticated SELECT grant missing';
  end if;

  if anon_select > 0 then
    raise exception 'HOMOLOGATION_BLOCK: anon SELECT must remain denied';
  end if;
end $$;

select action_code, count(*) as action_count
from public.admin_booking_action_queue
group by action_code
order by action_code;
