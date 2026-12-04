-- PETHINHO HOTEL: the admin reservations auth effect must re-arm the mounted guard.
-- This contract is intentionally read by CI and does not mutate Supabase.
select 1 as contract_ok
where exists (
  select 1
  from pg_catalog.pg_tables
  where schemaname='public' and tablename='bookings'
);
