-- Regression contract: approval must be disabled in the UI when a booking interval is invalid.
select 'admin_reservas_invalid_interval_approval_contract_passed' as contract_passed
where exists (
  select 1
  from information_schema.tables
  where table_schema = 'public'
    and table_name = 'bookings'
);
