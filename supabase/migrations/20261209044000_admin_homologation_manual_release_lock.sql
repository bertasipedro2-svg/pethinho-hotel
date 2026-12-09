drop view if exists public.admin_homologation_gate;
create view public.admin_homologation_gate
with (security_invoker = true)
as
with readiness as (
  select coalesce(sum(issue_count),0)::bigint as issue_count
  from public.admin_operational_readiness_issues
),
integrity as (
  select
    count(*) filter (where status <> 'completed' and ends_at >= now())::bigint as issue_count,
    count(*) filter (where status = 'completed' or ends_at < now())::bigint as historical_issue_count
  from public.admin_booking_integrity_issues
),
capacity as (
  select count(*)::bigint as issue_count from public.admin_accommodation_capacity_audit where audit_code <> 'ok'
),
lifecycle as (select count(*)::bigint as issue_count from public.admin_booking_lifecycle_issues),
checkin_checkout as (select count(*)::bigint as issue_count from public.admin_booking_checkin_checkout_issues),
calendar as (select count(*)::bigint as issue_count from public.admin_booking_calendar_daily_occupancy_issues),
finance as (select count(*)::bigint as issue_count from public.admin_finance_settlement_issues),
active_catalog as (
  select
    (select count(*) from public.accommodations where active = true)::bigint as active_accommodations,
    (select coalesce(sum(capacity),0) from public.accommodations where active = true)::bigint as active_capacity,
    (select count(*) from public.services where active = true)::bigint as active_services
),
counts as (
  select
    r.issue_count as readiness_issue_count,
    i.issue_count as integrity_issue_count,
    i.historical_issue_count,
    c.issue_count as capacity_issue_count,
    l.issue_count as lifecycle_issue_count,
    cc.issue_count as checkin_checkout_issue_count,
    cal.issue_count as calendar_issue_count,
    f.issue_count as finance_issue_count,
    ac.active_accommodations,
    ac.active_capacity,
    ac.active_services,
    (r.issue_count + i.issue_count + c.issue_count + l.issue_count + cc.issue_count + cal.issue_count + f.issue_count)::bigint as blocking_issue_count
  from readiness r
  cross join integrity i
  cross join capacity c
  cross join lifecycle l
  cross join checkin_checkout cc
  cross join calendar cal
  cross join finance f
  cross join active_catalog ac
)
select *,
  (blocking_issue_count = 0 and active_accommodations > 0 and active_capacity > 0 and active_services > 0) as operational_gate_passed,
  false as reservations_activation_allowed,
  true as manual_release_required,
  'Reservas reais permanecem bloqueadas até aprovação manual após homologação integrada.'::text as reservations_lock_reason
from counts;