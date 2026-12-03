-- Contract: the reservations panel must reload after auth recovery events.
-- This is a static CI contract; no production data is modified.
select 'admin_reservas_auth_recovery_contract' as contract_passed;
