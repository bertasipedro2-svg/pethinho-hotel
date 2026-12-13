create or replace view public.admin_service_catalog_update_readiness
with (security_invoker = true)
as
select
  s.id as service_id,
  s.name,
  s.description,
  s.price_cents,
  s.duration_minutes,
  s.active,
  (nullif(btrim(coalesce(s.name,'')), '') is not null
    and length(btrim(s.name)) between 2 and 120) as name_valid,
  (s.price_cents is null or (s.price_cents between 0 and 100000000)) as price_valid,
  (s.duration_minutes is null or (s.duration_minutes between 1 and 1440)) as duration_valid,
  (s.active and s.price_cents is not null and s.price_cents between 0 and 100000000
    and s.duration_minutes is not null and s.duration_minutes between 1 and 1440) as active_catalog_valid,
  case
    when nullif(btrim(coalesce(s.name,'')), '') is null
      or length(btrim(s.name)) not between 2 and 120
      then 'invalid_name'
    when s.price_cents is not null and (s.price_cents < 0 or s.price_cents > 100000000)
      then 'invalid_price'
    when s.duration_minutes is not null and (s.duration_minutes < 1 or s.duration_minutes > 1440)
      then 'invalid_duration'
    when s.active and (s.price_cents is null or s.duration_minutes is null)
      then 'active_requires_price_and_duration'
    else 'ready_for_admin_update'
  end as update_status
from public.services s;

revoke all on public.admin_service_catalog_update_readiness from public, anon;
grant select on public.admin_service_catalog_update_readiness to authenticated;
