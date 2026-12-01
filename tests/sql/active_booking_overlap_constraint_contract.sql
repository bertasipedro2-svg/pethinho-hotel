-- Regression contract: active bookings sharing an accommodation cannot overlap.
-- The database migration must provide an exclusion constraint over the accommodation
-- and half-open time range for active operational statuses.
select 1 as active_booking_overlap_constraint_contract_passed
where exists (
  select 1
  from pg_constraint
  where conrelid='public.bookings'::regclass
    and conname='bookings_active_accommodation_no_overlap'
    and contype='x'
);
