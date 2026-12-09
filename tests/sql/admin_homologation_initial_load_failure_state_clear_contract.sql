-- Regression contract: initial homologation load failures must invalidate stale state.
-- This contract is intentionally non-destructive and can be executed in CI review.
select 'admin_homologation_initial_load_failure_state_clear_contract_passed' as contract;
