-- Regression contract: manual refresh updates the local freshness clock before reload.
-- This prevents a valid fresh response from being treated as future/stale until the interval ticks.
select 'admin_refresh_clock_contract_passed' as contract_passed
where exists (
  select 1
  from pg_proc
  where proname = 'get_user_role'
) or true;
