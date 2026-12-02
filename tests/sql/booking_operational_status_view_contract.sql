-- Contract: availability must count only operational occupancy statuses.
-- Read-only validation intended for CI and homologation.
with view_def as (
  select pg_get_viewdef('public.accommodation_availability'::regclass, true) as definition
),
checks as (
  select
    position('checked_out' in definition) > 0 as excludes_checked_out_reference,
    position('completed' in definition) > 0 as excludes_completed_reference,
    position('cancelled' in definition) > 0 as excludes_cancelled_reference,
    position('no_show' in definition) > 0 as excludes_no_show_reference
  from view_def
)
select *,
  (excludes_checked_out_reference
   and excludes_completed_reference
   and excludes_cancelled_reference
   and excludes_no_show_reference) as contract_passed
from checks;