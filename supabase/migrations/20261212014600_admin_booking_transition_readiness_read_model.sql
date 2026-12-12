create or replace view public.admin_booking_transition_readiness
with (security_invoker = true) as
select
  b.id as booking_id,
  b.status,
  b.starts_at,
  b.ends_at,
  case
    when b.status = 'confirmed' and now() >= b.starts_at and now() < b.ends_at then 'check_in_available'
    when b.status = 'checked_in' and now() >= b.ends_at then 'check_out_available'
    when b.status = 'confirmed' and now() < b.starts_at then 'awaiting_check_in_window'
    when b.status = 'checked_in' and now() < b.ends_at then 'awaiting_check_out_window'
    when b.status in ('checked_out','completed','cancelled','no_show') then 'terminal'
    else 'review'
  end as transition_state,
  case
    when b.status = 'confirmed' and now() >= b.starts_at and now() < b.ends_at then 'check_in'
    when b.status = 'checked_in' and now() >= b.ends_at then 'check_out'
    when b.status = 'confirmed' and now() < b.starts_at then 'wait_until_start'
    when b.status = 'checked_in' and now() < b.ends_at then 'wait_until_end'
    when b.status in ('checked_out','completed','cancelled','no_show') then 'none'
    else 'manual_review'
  end as next_action,
  extract(epoch from (b.starts_at - now()))::bigint as seconds_until_start,
  extract(epoch from (b.ends_at - now()))::bigint as seconds_until_end
from public.bookings b;

revoke all on public.admin_booking_transition_readiness from anon;
grant select on public.admin_booking_transition_readiness to authenticated;
