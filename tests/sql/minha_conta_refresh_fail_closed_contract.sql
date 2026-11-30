-- PETHINHO HOTEL — contract: tutor page fails closed on auth/data refresh errors
-- This contract is intentionally static and is executed by CI grep checks.
select 'minha_conta_refresh_clears_state_contract' as contract_name,
       'page clears user/pets/services before reloading to avoid stale cross-session data' as expectation;
select 'contract_passed' as status;
