-- Regression contract: canonical booking/finance constraints must exist once.
with expected as (
  select 'bookings_time_order_check'::text as conname, 'bookings'::text as rel
  union all select 'bookings_status_check','bookings'
  union all select 'bookings_operational_accommodation_required','bookings'
  union all select 'bookings_active_accommodation_no_overlap','bookings'
  union all select 'bookings_no_overlapping_pet_stays','bookings'
  union all select 'finance_entries_amount_cents_check','finance_entries'
  union all select 'finance_entries_kind_check','finance_entries'
  union all select 'finance_entries_description_check','finance_entries'
  union all select 'finance_entries_settled_on_after_due_on_chk','finance_entries'
), present as (
  select c.conname, rel.relname as rel
  from pg_constraint c join pg_class rel on rel.oid=c.conrelid
  where rel.relnamespace='public'::regnamespace
    and c.conname in (select conname from expected)
), duplicate_invariants as (
  select count(*) filter (where conname in ('bookings_time_order_check')) as canonical_booking,
         count(*) filter (where conname in ('finance_entries_settled_on_after_due_on_chk')) as canonical_finance,
         (select count(*) from pg_constraint c join pg_class rel on rel.oid=c.conrelid
          where rel.relname='bookings' and pg_get_constraintdef(c.oid)='CHECK ((ends_at > starts_at))') as duplicate_booking_interval_defs,
         (select count(*) from pg_constraint c join pg_class rel on rel.oid=c.conrelid
          where rel.relname='finance_entries' and pg_get_constraintdef(c.oid)='CHECK (((settled_on IS NULL) OR (settled_on >= due_on)))') as duplicate_finance_settlement_defs
  from present
)
select case when
  (select count(*) from expected e left join present p using(conname,rel) where p.conname is null)=0
  and (select canonical_booking from duplicate_invariants)=1
  and (select canonical_finance from duplicate_invariants)=1
  and (select duplicate_booking_interval_defs from duplicate_invariants)=1
  and (select duplicate_finance_settlement_defs from duplicate_invariants)=1
then 'booking_constraint_dedup_contract_passed' else 'booking_constraint_dedup_contract_failed' end as result;
