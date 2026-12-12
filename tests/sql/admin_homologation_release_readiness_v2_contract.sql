-- Contract: admin_homologation_release_readiness_v2
select
  count(*) = 1 as singleton,
  bool_and(release_ready = false) as remains_blocked_until_homologation,
  bool_and(security_posture_passed) as security_passed,
  bool_and(anon_exposure_passed) as anon_exposure_passed,
  bool_and(security_invoker_passed) as security_invoker_passed,
  bool_or('active_service_duration_invalid' = any(blocking_reasons)) as flags_service_blocker,
  bool_or('registration_incomplete' = any(blocking_reasons)) as flags_registration_blocker,
  bool_or('no_operational_booking_for_transition_test' = any(blocking_reasons)) as flags_transition_blocker
from public.admin_homologation_release_readiness_v2;

select has_table_privilege('anon','public.admin_homologation_release_readiness_v2','select') = false as anon_select_denied;
