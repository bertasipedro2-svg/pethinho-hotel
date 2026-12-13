select
  count(*) >= 3 as has_baseline_cases,
  bool_and(expected_allowed = false) filter (where test_case like 'missing_booking%') as missing_booking_cases_blocked,
  bool_and(expected_reason = 'unsupported_target_status') filter (where test_case = 'unsupported_target_status') as unsupported_case_defined,
  count(*) filter (where test_case = 'existing_booking_current_state') = (select count(*) from public.bookings) as existing_booking_coverage
from public.admin_transition_test_matrix;