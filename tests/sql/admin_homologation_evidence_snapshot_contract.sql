-- Homologation contract: evidence snapshot remains read-only and keeps real-booking activation locked.
select
  (c.reloptions @> array['security_invoker=true']) as security_invoker_enabled
from pg_class c
join pg_namespace n on n.oid=c.relnamespace
where n.nspname='public'
  and c.relname='admin_homologation_evidence_snapshot';

select
  count(*) filter (where grantee='anon' and privilege_type='SELECT') as anon_select_grants,
  count(*) filter (where grantee='authenticated' and privilege_type='SELECT') as authenticated_select_grants
from information_schema.role_table_grants
where table_schema='public'
  and table_name='admin_homologation_evidence_snapshot';

select
  operational_gate_passed,
  reservations_activation_allowed,
  manual_release_required,
  blocking_issue_count,
  explicit_blocker_count
from public.admin_homologation_evidence_snapshot;
