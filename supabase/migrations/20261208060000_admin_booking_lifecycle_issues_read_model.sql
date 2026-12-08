create or replace view public.admin_booking_lifecycle_issues
with (security_invoker = true) as
select
  b.id as booking_id,
  b.status,
  b.starts_at,
  b.ends_at,
  case
    when b.status in ('checked_out','completed') and not exists (
      select 1 from public.booking_status_history h
      where h.booking_id = b.id and h.status = 'checked_in'
    ) then 'terminal_without_check_in'
    when b.status = 'completed' and not exists (
      select 1 from public.booking_status_history h
      where h.booking_id = b.id and h.status = 'checked_out'
    ) then 'completed_without_check_out'
    when b.status = 'checked_in' and b.starts_at > now() then 'checked_in_before_start'
    when b.status in ('checked_out','completed') and b.ends_at > now() then 'closed_before_end'
    else null
  end as issue_code
from public.bookings b
where
  (b.status in ('checked_out','completed') and not exists (
    select 1 from public.booking_status_history h
    where h.booking_id = b.id and h.status = 'checked_in'
  ))
  or (b.status = 'completed' and not exists (
    select 1 from public.booking_status_history h
    where h.booking_id = b.id and h.status = 'checked_out'
  ))
  or (b.status = 'checked_in' and b.starts_at > now())
  or (b.status in ('checked_out','completed') and b.ends_at > now());