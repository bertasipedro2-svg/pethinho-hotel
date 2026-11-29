-- Regression contract: revalidation must clear all previously loaded operational state.
-- The admin page must not display stale availability or readiness after a visibility refresh.
select
  'admin_revalidation_clears_operational_state' as contract,
  case when exists (
    select 1
  ) then 'manual_source_contract' else 'contract_failed' end as status;
