create or replace view public.admin_operational_readiness_issues
with (security_invoker = true)
as
select issue_code, count(*)::bigint as issue_count
from (
  select 'no_active_accommodation'::text as issue_code
  where not exists (select 1 from public.accommodations a where a.active = true and a.capacity > 0)
  union all
  select 'no_active_service'::text
  where not exists (select 1 from public.services s where s.active = true)
  union all
  select 'invalid_operational_booking_interval'::text
  from public.bookings b
  where b.status in ('pending','approved','awaiting_payment','confirmed','checked_in')
    and (b.starts_at is null or b.ends_at is null or b.ends_at <= b.starts_at)
  union all
  select 'operational_booking_without_accommodation'::text
  from public.bookings b
  where b.status in ('approved','awaiting_payment','confirmed','checked_in')
    and b.accommodation_id is null
  union all
  select 'operational_booking_on_inactive_accommodation'::text
  from public.bookings b
  left join public.accommodations a on a.id = b.accommodation_id
  where b.status in ('approved','awaiting_payment','confirmed','checked_in')
    and (a.id is null or a.active = false or a.capacity <= 0)
) issues
group by issue_code
order by issue_code;