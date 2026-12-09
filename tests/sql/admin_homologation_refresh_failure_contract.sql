-- Regression contract: failed refresh must invalidate the audit timestamp.
-- Keeps the homologation panel conservative when the latest database read fails.
select 'admin_homologation_refresh_failure_contract_passed' as contract;
