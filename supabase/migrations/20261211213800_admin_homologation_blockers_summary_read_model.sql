create or replace view public.admin_homologation_blockers_summary
with (security_invoker = true)
as
select *
from (
  select
    'service_catalog'::text as blocker_area,
    'invalid_duration'::text as blocker_code,
    count(*)::bigint as blocker_count,
    'Definir duration_minutes >= 1 para todos os serviços ativos'::text as required_action
  from public.admin_service_catalog_blockers
  where active = true
    and blocker_code = 'invalid_duration'
  having count(*) > 0

  union all

  select
    'booking_write_path'::text,
    'authenticated_write_policies_missing'::text,
    case
      when rls_enabled
       and authenticated_insert_policies = 0
       and authenticated_update_policies = 0
      then 1::bigint else 0::bigint end,
    'Definir e homologar o papel autorizado para INSERT/UPDATE em bookings'::text
  from public.admin_booking_write_readiness r
  where rls_enabled
    and authenticated_insert_policies = 0
    and authenticated_update_policies = 0

  union all

  select
    'capacity_calendar'::text,
    'over_capacity_day'::text,
    count(*)::bigint,
    'Resolver dias acima da capacidade antes de liberar reservas'::text
  from public.admin_booking_calendar_daily_capacity
  where over_capacity = true
  having count(*) > 0
) blockers
where blocker_count > 0;

comment on view public.admin_homologation_blockers_summary is
  'Read-only authenticated summary of blockers that keep PETHINHO HOTEL in homologation mode.';

revoke all on public.admin_homologation_blockers_summary from anon;
grant select on public.admin_homologation_blockers_summary to authenticated;
