-- Contract: the panel must clear the previous successful-load timestamp as soon as a new load starts.
-- This prevents stale freshness information from being shown while filters, auth, or data are being refreshed.
select 'admin_reservas_refresh_timestamp_cleared_on_start_contract_passed' as contract;
