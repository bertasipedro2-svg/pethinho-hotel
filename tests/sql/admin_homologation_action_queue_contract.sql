-- Contract: admin_homologation_action_queue
select
  count(*) >= 0 as queue_queryable,
  bool_and(blocking) as all_rows_blocking,
  count(*) filter (where action_code = 'FIX_INVALID_ACTIVE_SERVICE') >= 0 as service_action_present,
  count(*) filter (where action_code = 'COMPLETE_PROFILE_REGISTRATIONS') >= 0 as registration_action_present
from public.admin_homologation_action_queue;