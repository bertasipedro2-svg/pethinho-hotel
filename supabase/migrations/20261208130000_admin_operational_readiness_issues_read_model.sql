create or replace view public.admin_operational_readiness_issues
with (security_invoker = true)
as
select 'missing_active_accommodation'::text as issue_code, count(*)::bigint as issue_count
from public.accommodations
where active = true
having count(*) = 0
union all
select 'missing_active_service'::text, count(*)::bigint
from public.services
where active = true
having count(*) = 0
union all
select 'invalid_accommodation_capacity'::text, count(*)::bigint
from public.accommodations
where capacity <= 0
having count(*) > 0
union all
select 'blank_accommodation_name'::text, count(*)::bigint
from public.accommodations
where length(btrim(name)) = 0
having count(*) > 0
union all
select 'blank_service_name'::text, count(*)::bigint
from public.services
where length(btrim(name)) = 0
having count(*) > 0
union all
select 'invalid_active_booking_interval'::text, count(*)::bigint
from public.bookings
where status in ('pending','approved','awaiting_payment','confirmed','checked_in')
  and (starts_at is null or ends_at is null or starts_at >= ends_at)
having count(*) > 0;