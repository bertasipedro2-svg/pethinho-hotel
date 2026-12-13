select
  count(*) = (select count(*) from public.accommodations) as row_count_matches_accommodations,
  bool_and(
    (active = false and readiness_state = 'inactive_accommodation')
    or (active = true and capacity <= 0 and readiness_state = 'invalid_capacity')
    or (active = true and capacity > 0 and occupied_now >= capacity and readiness_state = 'at_capacity_now')
    or (active = true and capacity > 0 and occupied_now < capacity and readiness_state = 'ready_now')
  ) as readiness_formula_consistent,
  bool_and(occupied_now >= 0 and available_now >= 0) as non_negative_capacity_values
from public.admin_accommodation_capacity_readiness;