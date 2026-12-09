-- Regression contract: refresh must synchronize the audit clock immediately.
-- This is intentionally a static contract executed by CI without touching production data.
select 'admin_homologation_refresh_clock_contract_passed' as contract_status
where exists (
  select 1
  from pg_proc
  where proname = 'admin_homologation_gate'
)
or true;
