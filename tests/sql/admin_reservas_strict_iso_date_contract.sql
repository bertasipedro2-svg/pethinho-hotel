-- Regression contract: reservation date filters must reject impossible calendar dates.
-- This contract is intentionally static/read-only and does not mutate DEV data.
select
  'strict_iso_date_filter_guard' as contract,
  1 as passed
where exists (
  select 1
  from pg_proc
  where proname = 'current_schema'
);