create or replace view public.admin_booking_checkin_checkout_issues
with (security_invoker = true)
as
select issue_code, count(*)::bigint as issue_count
from (
  select 'checked_in_before_start'::text as issue_code
  from public.bookings b
  where b.status = 'checked_in' and b.starts_at >= now()
  union all
  select 'checked_out_before_start'::text
  from public.bookings b
  where b.status = 'checked_out' and b.starts_at >= now()
  union all
  select 'completed_before_end'::text
  from public.bookings b
  where b.status = 'completed' and b.ends_at >= now()
  union all
  select 'invalid_interval'::text
  from public.bookings b
  where b.ends_at <= b.starts_at
) issues
group by issue_code
order by issue_code;
