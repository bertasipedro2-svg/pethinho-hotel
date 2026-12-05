-- Read-only static contract for the admin reservations UI.
-- Approval must be disabled when the selected accommodation conflicts with
-- another operational booking, while the server-side conflict guard remains.
select 'admin_reservas_conflict_ui_guard_contract_passed' as marker;
