create or replace view public.admin_booking_action_queue
with (security_invoker = true)
as
select
  b.id as booking_id,
  b.status,
  b.starts_at,
  b.ends_at,
  case
    when b.status = 'pending' then 'await_confirmation'
    when b.status = 'confirmed' and b.starts_at <= now() and b.ends_at > now() then 'perform_check_in'
    when b.status = 'checked_in' and b.ends_at <= now() then 'perform_check_out'
    when b.status in ('confirmed','pending') and b.starts_at > now() and b.starts_at <= now() + interval '24 hours' then 'upcoming_within_24h'
    else 'monitor'
  end as action_code,
  case
    when b.status = 'pending' then 1
    when b.status = 'checked_in' and b.ends_at <= now() then 2
    when b.status = 'confirmed' and b.starts_at <= now() and b.ends_at > now() then 3
    when b.status in ('confirmed','pending') and b.starts_at > now() and b.starts_at <= now() + interval '24 hours' then 4
    else 9
  end as priority,
  case
    when b.status = 'pending' then b.created_at
    when b.status = 'checked_in' then b.ends_at
    else b.starts_at
  end as action_due_at
from public.bookings b
where
  b.status in ('pending','confirmed','checked_in')
  and (
    b.status = 'pending'
    or (b.status = 'confirmed' and b.starts_at <= now() + interval '24 hours')
    or (b.status = 'checked_in' and b.ends_at <= now())
  );

comment on view public.admin_booking_action_queue is
  'Read-only operational queue for homologation: surfaces pending confirmations and check-in/check-out actions without enabling real reservations.';

grant select on public.admin_booking_action_queue to authenticated;
