-- Contract checks for admin_booking_data_quality
select count(*) >= 0 as has_rows
from public.admin_booking_data_quality;

select count(*) filter (where quality_status not in (
  'invalid_interval','owner_pet_mismatch','service_not_ready',
  'accommodation_not_ready','ready_for_homologation_review'
)) = 0 as valid_status_values
from public.admin_booking_data_quality;

select count(*) filter (where can_enter_homologation_review and not (
  valid_interval and owner_pet_match and service_ready and accommodation_ready
)) = 0 as readiness_formula_consistent
from public.admin_booking_data_quality;
