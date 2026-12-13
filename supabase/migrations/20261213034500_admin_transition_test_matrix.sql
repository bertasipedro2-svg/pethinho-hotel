create or replace view public.admin_transition_test_matrix
with (security_invoker = true)
as
select *
from (
  values
    ('missing_booking_checkin'::text, null::uuid, 'checked_in'::text, false, 'booking_not_found'::text),
    ('missing_booking_checkout'::text, null::uuid, 'checked_out'::text, false, 'booking_not_found'::text),
    ('unsupported_target_status'::text, null::uuid, 'pending'::text, false, 'unsupported_target_status'::text)
) v(test_case, booking_id, target_status, expected_allowed, expected_reason)
union all
select
  'existing_booking_current_state'::text,
  b.id,
  'checked_in'::text,
  (b.status in ('confirmed','awaiting_payment') and now() >= b.starts_at),
  case
    when b.status not in ('confirmed','awaiting_payment') then 'current_status_not_checkin_ready'
    when now() < b.starts_at then 'checkin_too_early'
    else 'allowed'
  end
from public.bookings b
order by test_case, booking_id;

revoke all on public.admin_transition_test_matrix from public, anon, authenticated;
grant select on public.admin_transition_test_matrix to authenticated;