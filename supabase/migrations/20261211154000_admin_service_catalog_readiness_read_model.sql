create or replace view public.admin_service_catalog_readiness
with (security_invoker = true)
as
select
  count(*) filter (where active) as active_service_count,
  count(*) filter (where active and (duration_minutes is null or duration_minutes <= 0)) as active_invalid_duration_count,
  count(*) filter (
    where active
      and lower(trim(name)) in (
        select lower(trim(name))
        from public.services
        where active
        group by lower(trim(name))
        having count(*) > 1
      )
  ) as active_duplicate_name_row_count,
  case
    when count(*) filter (where active) = 0 then 'blocked_no_active_service'
    when count(*) filter (where active and (duration_minutes is null or duration_minutes <= 0)) > 0 then 'blocked_invalid_duration'
    when count(*) filter (
      where active
        and lower(trim(name)) in (
          select lower(trim(name))
          from public.services
          where active
          group by lower(trim(name))
          having count(*) > 1
        )
    ) > 0 then 'blocked_duplicate_name'
    else 'ready'
  end as readiness_status
from public.services;

revoke all on public.admin_service_catalog_readiness from anon;
grant select on public.admin_service_catalog_readiness to authenticated;