-- Contract: database availability view must count only operational statuses.
with definition as (
  select pg_get_viewdef('public.accommodation_availability'::regclass, true) as sql
)
select
  position('approved' in lower(sql)) > 0
  and position('confirmed' in lower(sql)) > 0
  and position('checked_in' in lower(sql)) > 0
  and position('awaiting_payment' in lower(sql)) = 0 as operational_status_filter_present
from definition;