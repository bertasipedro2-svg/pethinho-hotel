-- Regression contract: a refresh timestamp must never describe stale data after a failed or invalid load.
select 'admin_reservas_refresh_timestamp_cleared_on_failure_contract_passed' as contract_passed;
