create or replace view public.admin_homologation_transition_evidence
with (security_invoker = true)
as
select
  count(*) filter (where b.status in ('confirmed','awaiting_payment')) as checkin_ready_bookings,
  count(*) filter (where b.status = 'checked_in') as checked_in_bookings,
  count(*) filter (where b.status = 'checked_out') as checked_out_bookings,
  count(*) filter (where b.status = 'completed') as completed_bookings,
  count(*) filter (
    where b.status in ('confirmed','awaiting_payment')
      and b.starts_at <= now()
      and b.ends_at > now()
  ) as checkin_window_open_bookings,
  count(*) filter (
    where b.status = 'checked_in'
      and b.ends_at <= now()
  ) as checkout_window_open_bookings,
  coalesce(bool_and(
    b.status not in ('confirmed','awaiting_payment')
    or (b.starts_at is not null and b.ends_at is not null and b.ends_at > b.starts_at)
  ), true) as booking_intervals_valid,
  case
    when count(*) filter (where b.status in ('confirmed','awaiting_payment') and b.starts_at <= now() and b.ends_at > now()) > 0
      then 'checkin_window_available'
    when count(*) filter (where b.status in ('confirmed','awaiting_payment')) > 0
      then 'checkin_window_not_open'
    else 'no_checkin_ready_booking'
  end as transition_state,
  now() as evaluated_at
from public.bookings b;

revoke all on public.admin_homologation_transition_evidence from anon, public;
grant select on public.admin_homologation_transition_evidence to authenticated;
