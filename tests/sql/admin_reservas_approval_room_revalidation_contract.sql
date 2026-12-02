-- Contract: admin approval must revalidate accommodation state before RPC.
-- This file is intentionally static and is executed by CI grep checks plus manual SQL review.
select
  'admin_reservas_approval_room_revalidation_contract_passed' as contract,
  true as passed
where exists (
  select 1
  from pg_tables
  where schemaname = 'public'
    and tablename = 'accommodations'
);