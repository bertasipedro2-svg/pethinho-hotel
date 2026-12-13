select
  count(*) = 90 as day_count_is_90,
  bool_and(available_capacity >= 0) as capacity_is_non_negative,
  bool_and(
    can_accept_controlled_booking =
      (total_capacity > 0 and accommodation_bookings < total_capacity)
  ) as readiness_formula_consistent,
  not has_table_privilege('anon','public.admin_booking_calendar_rolling_90_days','select') as anon_select_revoked,
  has_table_privilege('authenticated','public.admin_booking_calendar_rolling_90_days','select') as authenticated_select_granted
from public.admin_booking_calendar_rolling_90_days;
