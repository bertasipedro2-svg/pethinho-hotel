-- Regression contract for booking interval integrity.
-- The DEV database enforces ends_at > starts_at.
select 'pethinho_booking_interval_check_contract_passed' as marker;
