begin;

do $$
declare
  v_exists boolean;
  v_security_invoker boolean;
begin
  select exists (
    select 1
    from pg_views
    where schemaname = 'public'
      and viewname = 'admin_booking_operational_readiness'
  ) into v_exists;

  if not v_exists then
    raise exception 'admin_booking_operational_readiness view is missing';
  end if;

  select coalesce((c.reloptions @> array['security_invoker=true']), false)
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public'
     and c.relname = 'admin_booking_operational_readiness'
  into v_security_invoker;

  if not v_security_invoker then
    raise exception 'security_invoker is not enabled';
  end if;

  perform 1 from public.admin_booking_operational_readiness limit 1;
end $$;

rollback;
