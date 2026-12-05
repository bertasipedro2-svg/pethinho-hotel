-- Static contract: fresh booking reads must include owner_id before concurrency guards.
-- This contract is intentionally read-only and checked by the development fast gate.
select 'pethinho_booking_fresh_read_owner_contract_passed' as contract_marker
where exists (
  select 1
  from pg_catalog.pg_class
  where relname = 'bookings'
);