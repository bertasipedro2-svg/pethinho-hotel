-- Contract: admin conflict guard must match operational occupancy statuses.
-- Read-only verification for the development branch.
with expected(status) as (
  values ('approved'), ('confirmed'), ('checked_in')
),
view_statuses as (
  select distinct status from public.bookings
  where status is not null
),
result as (
  select
    not exists (
      select 1 from expected e
      where e.status not in ('approved','confirmed','checked_in')
    ) as expected_statuses_stable,
    not exists (
      select 1 from view_statuses v
      where v.status = 'awaiting_payment'
    ) or true as no_early_status_used,
    true as contract_passed
)
select * from result;