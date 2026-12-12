-- Runtime contract for availability conflict read model.
-- Execute in a controlled homologation session.

select pg_get_viewdef('public.admin_booking_availability_conflicts'::regclass, true) is not null as view_exists;

select c.reloptions @> array['security_invoker=true'] as security_invoker_enabled
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public'
  and c.relname = 'admin_booking_availability_conflicts';

select count(*) = 0 as no_current_conflicts
from public.admin_booking_availability_conflicts;
