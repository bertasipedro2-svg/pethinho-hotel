-- Homologation contract for public.admin_reservation_release_gate
begin;
select to_regclass('public.admin_reservation_release_gate') is not null as view_exists;
select reloptions @> array['security_invoker=true']::text[] as security_invoker
from pg_class where oid = 'public.admin_reservation_release_gate'::regclass;
select reservations_activation_allowed = false as reservations_locked,
       manual_release_required = false as no_implicit_release,
       integrity_checks_passed is not null as integrity_flag_present
from public.admin_reservation_release_gate;
rollback;