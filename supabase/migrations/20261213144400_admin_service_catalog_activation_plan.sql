create or replace view public.admin_service_catalog_activation_plan
with (security_invoker = true)
as
select
  s.id,
  s.name,
  s.active,
  s.price_cents,
  s.duration_minutes,
  case
    when s.active and coalesce(s.duration_minutes, 0) > 0 and coalesce(s.price_cents, 0) >= 0
      then 'already_operational'
    when not s.active and coalesce(s.duration_minutes, 0) > 0 and coalesce(s.price_cents, 0) >= 0
      then 'ready_to_activate'
    when coalesce(s.duration_minutes, 0) <= 0
      then 'define_duration'
    when coalesce(s.price_cents, -1) < 0
      then 'define_price'
    else 'review'
  end as action,
  (not s.active and coalesce(s.duration_minutes, 0) > 0 and coalesce(s.price_cents, 0) >= 0) as can_activate,
  (coalesce(s.duration_minutes, 0) > 0 and coalesce(s.price_cents, 0) >= 0) as catalog_data_valid
from public.services s
order by s.name;
revoke all on table public.admin_service_catalog_activation_plan from public, anon;
grant select on table public.admin_service_catalog_activation_plan to authenticated;