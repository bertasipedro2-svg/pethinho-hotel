-- Contract for public.admin_get_homologation_release_status()
-- Read-only release gate evidence; no reservation, payment, or publication side effects.

select
  release_blocked,
  invalid_active_services,
  incomplete_profiles,
  transition_candidates,
  operational_bookings,
  finance_entries,
  next_safe_action
from public.admin_get_homologation_release_status();

select
  has_function_privilege(
    'anon',
    'public.admin_get_homologation_release_status()',
    'EXECUTE'
  ) as anon_execute,
  has_function_privilege(
    'authenticated',
    'public.admin_get_homologation_release_status()',
    'EXECUTE'
  ) as authenticated_execute;

-- Expected:
-- release_blocked = true while any homologation prerequisite is unmet.
-- next_safe_action prioritizes the first blocker.
-- anon_execute = false.
-- authenticated_execute = true.
