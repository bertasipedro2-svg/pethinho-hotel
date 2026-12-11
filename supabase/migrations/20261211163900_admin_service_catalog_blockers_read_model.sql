create or replace view public.admin_service_catalog_blockers
with (security_invoker = true)
as
select
  s.id,
  s.name,
  s.active,
  s.price_cents,
  s.duration_minutes,
  case
    when s.active and (s.duration_minutes is null or s.duration_minutes <= 0)
      then 'invalid_duration'
    when s.active and lower(trim(s.name)) in (
      select lower(trim(name))
      from public.services
      where active
      group by lower(trim(name))
      having count(*) > 1
    )
      then 'duplicate_name'
    else null
  end as blocker_code
from public.services s
where s.active
  and (
    s.duration_minutes is null
    or s.duration_minutes <= 0
    or lower(trim(s.name)) in (
      select lower(trim(name))
      from public.services
      where active
      group by lower(trim(name))
      having count(*) > 1
    )
  );

revoke all on public.admin_service_catalog_blockers from anon;
grant select on public.admin_service_catalog_blockers to authenticated;