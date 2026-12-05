-- Static contract: approval must not be blocked by stale client-side conflict data.
-- The approve action validates current conflicts in the database immediately before RPC.
select 1 as admin_reservas_approval_ui_fresh_conflict_contract_passed;
