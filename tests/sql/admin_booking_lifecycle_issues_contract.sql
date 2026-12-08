select
  to_regclass('public.admin_booking_lifecycle_issues') is not null as view_present,
  exists (
    select 1
    from pg_views
    where schemaname='public'
      and viewname='admin_booking_lifecycle_issues'
      and definition ilike '%security_invoker%'
  ) as security_invoker_present,
  'admin_booking_lifecycle_contract_passed' as contract_marker;