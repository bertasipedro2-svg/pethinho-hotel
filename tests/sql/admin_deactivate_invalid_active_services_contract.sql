-- Contract: invalid active services must not remain operational.
select count(*) as invalid_active_services
from public.services
where active = true
  and (duration_minutes is null or duration_minutes <= 0);

-- Expected result: 0
