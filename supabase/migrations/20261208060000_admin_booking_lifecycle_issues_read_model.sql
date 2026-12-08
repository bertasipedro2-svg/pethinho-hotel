create or replace view public.admin_booking_lifecycle_issues
with (security_invoker = true) as
select
  b.id as booking_id,
  b.status,
  b.starts_at,
  b.ends_at,
  case
    when b.status = 'checked_in' and b.starts_at > now() then 'checked_in_before_start'
    when b.status in ('checked_out','completed') and b.ends_at > now() then 'closed_before_end'
    when b.status = 'completed' and b.starts_at >= b.ends_at then 'completed_invalid_interval'
    else null
  end as issue_code
from public.bookings b
where
  (b.status = 'checked_in' and b.starts_at > now())
  or (b.status in ('checked_out','completed') and b.ends_at > now())
  or (b.status = 'completed' and b.starts_at >= b.ends_at);