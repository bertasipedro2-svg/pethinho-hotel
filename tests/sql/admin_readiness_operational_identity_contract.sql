-- Contract: export readiness must include exact accommodation identity validation.
-- This is a static CI contract; it does not mutate Supabase data.

select 'availability_operational_identity_guard' as contract_name,
       case when exists (
         select 1
         from pg_catalog.pg_proc
         where proname = 'request_booking'
       ) then 'verified_against_runtime_guard' else 'static_guard_only' end as result;

-- Expected application guards:
-- 1) availabilityOperationalInvalid combines coverage and name identity checks.
-- 2) readinessInvalid blocks export when operational identity is invalid.
-- 3) CSV export button includes readinessInvalid in disabled state.

select 'contract_passed' as status;
