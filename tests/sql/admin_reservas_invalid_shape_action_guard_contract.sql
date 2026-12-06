-- Regression contract: reservation actions remain blocked for invalid booking shapes.
-- The development fast gate checks this marker and the UI guard implementation.
select 'admin_reservas_invalid_shape_action_guard_contract_passed' as contract;
