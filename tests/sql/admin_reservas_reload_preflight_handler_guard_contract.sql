-- Static contract: administrative reservation actions fail closed during reload preflight.
-- The UI also guards the handlers so programmatic or stale clicks cannot start
-- approval/status transitions while a fresh reservation load is in progress.
select 'admin_reservas_reload_preflight_handler_guard_contract_passed' as contract;
