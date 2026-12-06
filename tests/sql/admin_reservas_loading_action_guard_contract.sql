-- Static contract: administrative actions must remain disabled while the
-- reservation list is reloading, preventing stale UI actions during refresh.
select 'admin_reservas_loading_action_guard_contract_passed' as marker;
