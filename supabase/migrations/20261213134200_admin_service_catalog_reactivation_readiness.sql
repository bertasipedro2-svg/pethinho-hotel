create or replace view public.admin_service_catalog_reactivation_readiness
with (security_invoker = true)
as
select
  s.id as service_id,
  s.name,
  s.active,
  s.duration_minutes,
  case
    when s.active = true and coalesce(s.duration_minutes, 0) > 0 then true
    else false
  end as reactivation_ready,
  case
    when s.active = true and coalesce(s.duration_minutes, 0) > 0 then 'already_active_and_valid'
    when s.active = true and coalesce(s.duration_minutes, 0) <= 0 then 'active_duration_missing_or_invalid'
    when s.active = false and coalesce(s.duration_minutes, 0) <= 0 then 'inactive_duration_missing_or_invalid'
    else 'inactive_and_valid'
  end as readiness_reason
from public.services s;

revoke all on table public.admin_service_catalog_reactivation_readiness from public, anon;
grant select on table public.admin_service_catalog_reactivation_readiness to authenticated;
