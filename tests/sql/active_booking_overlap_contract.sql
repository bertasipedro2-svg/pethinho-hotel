-- PETHINHO HOTEL: active booking overlap contract
-- Read-only regression contract for homologation and CI review.
with active as (
  select id, accommodation_id, starts_at, ends_at
  from public.bookings
  where status in ('pending','approved','awaiting_payment','confirmed','checked_in')
),
overlaps as (
  select a.id
  from active a
  join active b
    on a.id < b.id
   and a.accommodation_id = b.accommodation_id
   and a.starts_at < b.ends_at
   and b.starts_at < a.ends_at
)
select
  (select count(*) from overlaps) as active_overlap_pairs,
  (select count(*) from public.bookings where ends_at <= starts_at) as invalid_intervals,
  ((select count(*) from overlaps) = 0
   and (select count(*) from public.bookings where ends_at <= starts_at) = 0) as contract_passed;
