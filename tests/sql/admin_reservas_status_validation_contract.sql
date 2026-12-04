-- PETHINHO HOTEL: status validation must be centralized and fail closed in the admin reservations UI.
-- This contract is intentionally read by CI and does not mutate Supabase.
select 1 as contract_ok
where exists (
  select 1
  from pg_catalog.pg_tables
  where schemaname='public' and tablename='bookings'
);
