select
  to_regclass('public.admin_accommodation_daily_availability') is not null as relation_present,
  exists (select 1 from pg_class c where c.oid = 'public.admin_accommodation_daily_availability'::regclass and c.relkind = 'v') as is_view,
  coalesce((select reloptions @> array['security_invoker=true'] from pg_class where oid = 'public.admin_accommodation_daily_availability'::regclass), false) as security_invoker,
  (select count(*) from public.admin_accommodation_daily_availability) as row_count,
  (select count(distinct day) from public.admin_accommodation_daily_availability) as day_count;