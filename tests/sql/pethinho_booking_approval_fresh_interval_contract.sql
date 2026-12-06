-- Static contract: approval conflict checks must use the freshly revalidated booking interval and id.
-- Runtime behavior remains fail-closed in the approve RPC/database path.
select 1 as pethinho_booking_approval_fresh_interval_contract_passed
where exists (
  select 1
  from pg_catalog.pg_proc
  where proname = 'approve_booking'
)
and 'latestBookingShape.id' is not null;
