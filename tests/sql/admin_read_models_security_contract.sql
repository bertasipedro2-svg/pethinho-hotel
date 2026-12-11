-- Homologation contract: administrative read models must not bypass caller RLS.
do $$
declare
  v_security_invoker text;
begin
  select coalesce((c.reloptions @> array['security_invoker=true'])::text, 'false')
    into v_security_invoker
  from pg_class c
  join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public'
    and c.relname = 'admin_booking_calendar_daily_capacity'
    and c.relkind = 'v';

  if coalesce(v_security_invoker, 'false') <> 'true' then
    raise exception 'HOMOLOGATION_BLOCK: admin_booking_calendar_daily_capacity must use security_invoker=true';
  end if;

  select coalesce((c.reloptions @> array['security_invoker=true'])::text, 'false')
    into v_security_invoker
  from pg_class c
  join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public'
    and c.relname = 'admin_booking_write_readiness'
    and c.relkind = 'v';

  if coalesce(v_security_invoker, 'false') <> 'true' then
    raise exception 'HOMOLOGATION_BLOCK: admin_booking_write_readiness must use security_invoker=true';
  end if;
end $$;
