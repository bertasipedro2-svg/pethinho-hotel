-- Contract: admin_check_booking_capacity
-- Run as an authenticated admin session in homologation.
select *
from public.admin_check_booking_capacity(
  'c5724619-8f35-4ce5-a81e-03595de59ece',
  '2026-12-13 10:00:00+00',
  '2026-12-13 12:00:00+00',
  1
);
-- Expected: capacity_available = true, reason = 'available' for the currently empty active room.

select *
from public.admin_check_booking_capacity(
  'c87a1597-6126-498c-bdb9-efe44531e689',
  '2026-12-13 10:00:00+00',
  '2026-12-13 12:00:00+00',
  0
);
-- Expected: capacity_available = false, reason = 'invalid_units'.

select has_function_privilege(
  current_user,
  'public.admin_check_booking_capacity(uuid,timestamptz,timestamptz,integer)',
  'EXECUTE'
) as callable_in_current_session;
