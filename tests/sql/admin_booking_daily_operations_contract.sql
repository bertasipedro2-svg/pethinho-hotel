do $$
begin
  if not exists (
    select 1
    from pg_views
    where schemaname = 'public'
      and viewname = 'admin_booking_daily_operations'
  ) then
    raise exception 'admin_booking_daily_operations view is missing';
  end if;

  if not exists (
    select 1
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public'
      and c.relname = 'admin_booking_daily_operations'
      and c.reloptions @> array['security_invoker=true']
  ) then
    raise exception 'admin_booking_daily_operations must use security_invoker=true';
  end if;

  if has_table_privilege('anon', 'public.admin_booking_daily_operations', 'SELECT') then
    raise exception 'anon must not read admin_booking_daily_operations';
  end if;
end $$;