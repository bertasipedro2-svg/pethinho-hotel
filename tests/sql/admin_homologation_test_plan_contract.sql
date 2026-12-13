-- Contract for public.admin_homologation_test_plan
select count(*) = 1 as exactly_one_row
from public.admin_homologation_test_plan;

select
  homologation_path_ready = false as blocked_until_homologation,
  next_safe_action = 'FIX_INVALID_ACTIVE_SERVICE' as expected_next_action,
  active_invalid_services >= 1 as invalid_active_service_detected,
  prerequisites_for_transition_test = false as transition_test_not_ready
from public.admin_homologation_test_plan;
