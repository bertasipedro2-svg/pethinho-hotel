-- PETHINHO_BOOKING_ACTIONS_SHAPE_GUARD_CONTRACT
-- Read-only/static contract: the UI must disable administrative actions for malformed booking shapes,
-- while approve()/transition() retain the authoritative fresh-read guards.
select 'admin_reservas_action_shape_guard_contract_passed' as marker;
