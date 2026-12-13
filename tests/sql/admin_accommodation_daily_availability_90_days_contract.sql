select
  count(*) = (select count(*) from public.accommodations where active = true and capacity > 0) * 90 as row_count_matches_active_accommodations,
  bool_and(available_capacity >= 0) as available_capacity_non_negative,
  bool_and(occupied_bookings >= 0) as occupied_bookings_non_negative,
  bool_and(can_accept_controlled_booking = (occupied_bookings < capacity)) as readiness_formula_consistent,
  bool_and(availability_status in ('available','at_capacity')) as valid_status_values
from public.admin_accommodation_daily_availability_90_days;
