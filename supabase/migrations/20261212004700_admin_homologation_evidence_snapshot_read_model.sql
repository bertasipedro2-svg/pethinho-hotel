create or replace view public.admin_homologation_evidence_snapshot
with (security_invoker = true)
as
select
  now() as captured_at,
  g.operational_gate_passed,
  g.reservations_activation_allowed,
  g.manual_release_required,
  g.reservations_lock_reason,
  g.blocking_issue_count,
  coalesce(b.blocker_count, 0)::bigint as explicit_blocker_count,
  k.profiles_count,
  k.pets_count,
  k.bookings_count,
  k.active_bookings_count,
  k.active_accommodations_count,
  k.active_capacity_total,
  k.active_services_count,
  k.finance_entries_count,
  k.income_cents,
  k.expense_cents
from public.admin_homologation_gate g
cross join public.admin_operational_kpis k
left join (
  select count(*)::bigint as blocker_count
  from public.admin_homologation_blockers_summary
) b on true;

revoke all on public.admin_homologation_evidence_snapshot from anon;
grant select on public.admin_homologation_evidence_snapshot to authenticated;
