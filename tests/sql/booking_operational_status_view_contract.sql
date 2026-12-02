-- Contract: availability counts only current operational occupancy statuses.
with view_def as (
  select pg_get_viewdef('public.accommodation_availability'::regclass, true) as definition
),
checks as (
  select
    position('approved' in definition) > 0 as approved_present,
    position('confirmed' in definition) > 0 as confirmed_present,
    position('checked_in' in definition) > 0 as checked_in_present,
    position('status = ANY' in definition) > 0 as status_filter_present
  from view_def
)
select *,
  (approved_present and confirmed_present and checked_in_present and status_filter_present) as contract_passed
from checks;