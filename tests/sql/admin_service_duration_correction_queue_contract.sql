begin;
select to_regclass('public.admin_service_duration_correction_queue') is not null as view_present;
select c.reloptions @> array['security_invoker=true'] as security_invoker
from pg_class c join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public' and c.relname = 'admin_service_duration_correction_queue';
select
  count(*) >= 0 as queryable,
  bool_and(blocks_activation = (duration_minutes is null or duration_minutes <= 0)) as blocker_logic_consistent
from public.admin_service_duration_correction_queue;
rollback;