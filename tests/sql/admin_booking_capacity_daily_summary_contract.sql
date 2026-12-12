-- PETHINHO HOTEL: contract for the administrative capacity summary.
-- Read-only assertions; safe to run in homologation.
begin;

do $$
declare
  has_view boolean;
  is_invoker boolean;
  row_count integer;
begin
  select exists (
    select 1
    from pg_views
    where schemaname='public'
      and viewname='admin_booking_capacity_daily_summary'
  ) into has_view;
  if not has_view then
    raise exception 'admin_booking_capacity_daily_summary view missing';
  end if;

  select (c.reloptions @> array['security_invoker=true'])
    into is_invoker
  from pg_class c
  join pg_namespace n on n.oid=c.relnamespace
  where n.nspname='public'
    and c.relname='admin_booking_capacity_daily_summary';

  if not coalesce(is_invoker,false) then
    raise exception 'security_invoker must be enabled';
  end if;

  select count(*) into row_count
  from public.admin_booking_capacity_daily_summary;

  if row_count <> 32 then
    raise exception 'expected 32 days in the operational horizon, got %', row_count;
  end if;
end $$;

rollback;
