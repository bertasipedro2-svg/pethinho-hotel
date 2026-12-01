-- Regression contract for the production DEV schema.
-- The overlap protection must not keep two identical GiST indexes.
select 1 as duplicate_booking_overlap_index_contract_passed
where not exists (
  select 1
  from pg_indexes a
  join pg_indexes b
    on a.schemaname=b.schemaname
   and a.tablename=b.tablename
   and a.indexdef=b.indexdef
   and a.indexname < b.indexname
  where a.schemaname='public'
    and a.tablename='bookings'
    and a.indexname in ('bookings_active_accommodation_no_overlap','bookings_active_accommodation_overlap_guard')
    and b.indexname in ('bookings_active_accommodation_no_overlap','bookings_active_accommodation_overlap_guard')
);