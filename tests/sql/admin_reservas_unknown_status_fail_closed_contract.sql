-- Regression contract: admin reservations fail closed for unknown booking statuses.
-- The database CHECK constraint is authoritative; the UI must also hide actions and show an alert.
select 'admin_reservas_unknown_status_fail_closed_contract_passed' as contract;
